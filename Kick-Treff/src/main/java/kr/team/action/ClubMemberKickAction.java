package kr.team.action;

import java.net.URLEncoder;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.team.dao.ClubMemberManageDAO;
import kr.util.AuthUtil;

/**
 * 클럽장 기준 선수 강퇴 Action.
 *
 * URL 예정:
 *   POST /user/team/members/kick.do
 *
 * 처리 조건:
 *   1. 로그인 상태
 *   2. 클럽장 권한
 *   3. 대상은 해당 클럽의 활동중인 일반 팀원
 *   4. 대상은 팀장 본인이 아니어야 함
 *   5. 대상은 팀장이 아니어야 함
 *
 * 처리 결과:
 *   1. clubs_member.status = 3(KICKED)
 *   2. 진행중/예정 매치 참석 확정 자동 취소
 *   3. 강퇴 대상자에게 알림 발송
 */
public class ClubMemberKickAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

        /*
         * 1. 로그인 체크
         */
        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int leaderUserNum = AuthUtil.getLoginUserNum(request);

        if (leaderUserNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        /*
         * 2. POST 요청만 허용
         */
        if (!"POST".equalsIgnoreCase(request.getMethod())) {
            return buildRedirect(request, "methodNotAllowed");
        }

        ClubMemberManageDAO dao = ClubMemberManageDAO.getInstance();

        /*
         * 3. 파라미터 수집
         *
         * JSP에서 clubNum, targetUserNum으로 보낼 예정이지만,
         * 기존 코드와 섞일 수 있어서 club_num, user_num도 같이 허용한다.
         */
        int clubNum = parseInt(request.getParameter("clubNum"), 0);

        if (clubNum <= 0) {
            clubNum = parseInt(request.getParameter("club_num"), 0);
        }

        /*
         * clubNum이 안 넘어와도 로그인 사용자의 관리 클럽을 다시 조회해서 보정한다.
         */
        if (clubNum <= 0) {
            clubNum = dao.getLeaderClubNum(leaderUserNum);
        }

        int targetUserNum = parseInt(request.getParameter("targetUserNum"), 0);

        if (targetUserNum <= 0) {
            targetUserNum = parseInt(request.getParameter("userNum"), 0);
        }

        if (targetUserNum <= 0) {
            targetUserNum = parseInt(request.getParameter("user_num"), 0);
        }

        String kickReason = trim(request.getParameter("kickReason"));

        if (kickReason.length() == 0) {
            kickReason = trim(request.getParameter("kick_reason"));
        }

        /*
         * 4. 기본 검증
         */
        if (clubNum <= 0) {
            return buildRedirect(request, "clubNotFound");
        }

        if (targetUserNum <= 0) {
            return buildRedirect(request, "invalidRequest");
        }

        if (kickReason.length() > 200) {
            return buildRedirect(request, "kickReasonTooLong");
        }

        /*
         * 5. 강퇴 처리
         *
         * 실제 권한 검증, 본인 강퇴 방지, 팀장 강퇴 방지,
         * 활동중 일반 팀원 여부 검증은 DAO 트랜잭션에서 최종 처리한다.
         */
        try {
            dao.kickMember(
                    leaderUserNum,
                    clubNum,
                    targetUserNum,
                    kickReason
            );

            return buildRedirect(request, "kickSuccess");

        } catch (IllegalStateException e) {
            String message = e.getMessage();

            if ("NOT_LEADER".equals(message)) {
                return buildRedirect(request, "notLeader");
            }

            if ("CANNOT_KICK_SELF".equals(message)) {
                return buildRedirect(request, "cannotKickSelf");
            }

            if ("MEMBER_NOT_FOUND".equals(message)) {
                return buildRedirect(request, "memberNotFound");
            }

            if ("MEMBER_NOT_ACTIVE".equals(message)) {
                return buildRedirect(request, "memberNotActive");
            }

            if ("CANNOT_KICK_LEADER".equals(message)) {
                return buildRedirect(request, "cannotKickLeader");
            }

            if ("KICK_FAILED".equals(message)) {
                return buildRedirect(request, "kickFailed");
            }

            e.printStackTrace();
            return buildRedirect(request, "kickFailed");

        } catch (IllegalArgumentException e) {
            if ("KICK_REASON_TOO_LONG".equals(e.getMessage())) {
                return buildRedirect(request, "kickReasonTooLong");
            }

            e.printStackTrace();
            return buildRedirect(request, "kickFailed");

        } catch (Exception e) {
            e.printStackTrace();
            return buildRedirect(request, "kickFailed");
        }
    }

    private String buildRedirect(HttpServletRequest request, String result) throws Exception {
        StringBuilder sb = new StringBuilder();

        /*
         * 목록 필터 유지
         */
        String status = trim(request.getParameter("status"));
        String keyword = trim(request.getParameter("keyword"));
        String page = trim(request.getParameter("page"));

        appendParam(sb, "status", status);
        appendParam(sb, "keyword", keyword);
        appendParam(sb, "page", page);
        appendParam(sb, "result", result);

        if (sb.length() == 0) {
            return "redirect:/user/team/members.do";
        }

        return "redirect:/user/team/members.do?" + sb.toString();
    }

    private void appendParam(StringBuilder sb, String key, String value) throws Exception {
        if (value == null || value.trim().length() == 0) {
            return;
        }

        if (sb.length() > 0) {
            sb.append("&");
        }

        sb.append(URLEncoder.encode(key, "UTF-8"));
        sb.append("=");
        sb.append(URLEncoder.encode(value.trim(), "UTF-8"));
    }

    private int parseInt(String value, int defaultValue) {
        try {
            if (value == null || value.trim().length() == 0) {
                return defaultValue;
            }

            return Integer.parseInt(value.trim());

        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }
}