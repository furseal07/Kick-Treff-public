package kr.team.action;

import java.net.URLEncoder;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.team.dao.ClubLeaveDAO;
import kr.team.vo.ClubLeaveInfoVO;
import kr.util.AuthUtil;

/**
 * 클럽 탈퇴 처리 Action.
 *
 * URL 예정:
 *   POST /user/team/leave/submit.do
 *
 * 처리 조건:
 *   1. 로그인 상태
 *   2. 현재 활동중인 클럽 소속
 *   3. 일반 팀원(MEMBER)
 *   4. 팀장은 탈퇴 불가
 *   5. 탈퇴 확인 체크 필수
 *   6. 예정/진행 매치 참석 확정이 있으면 경고 확인 체크 필수
 *
 * 처리 결과:
 *   1. clubs_member.status = 2(LEFT)
 *   2. 예정/진행 매치 참석 확정 상태를 참석 취소로 변경
 *   3. 팀장에게 알림 발송
 */
public class ClubLeaveAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

        /*
         * 1. 로그인 체크
         */
        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int userNum = AuthUtil.getLoginUserNum(request);

        if (userNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        /*
         * 2. POST 요청만 허용
         *
         * 클럽 탈퇴는 데이터 변경 작업이므로 GET 요청으로 처리하면 안 된다.
         */
        if (!"POST".equalsIgnoreCase(request.getMethod())) {
            return buildRedirect("methodNotAllowed");
        }

        ClubLeaveDAO dao = ClubLeaveDAO.getInstance();

        /*
         * 3. 현재 탈퇴 화면 정보 재조회
         *
         * 화면에서 봤던 정보만 믿지 않고,
         * 처리 직전에 다시 DB 상태를 조회한다.
         */
        ClubLeaveInfoVO leaveInfo = dao.getLeaveInfo(userNum);

        if (leaveInfo == null) {
            return buildRedirect("notInClub");
        }

        /*
         * 4. 일반 팀원 여부 1차 검증
         *
         * 최종 검증은 DAO 트랜잭션 내부에서 다시 수행한다.
         */
        if (!leaveInfo.isLeaveAllowed()) {
            if (leaveInfo.isLeader()) {
                return buildRedirect("leaderCannotLeave");
            }

            return buildRedirect("leaveNotAllowed");
        }

        /*
         * 5. 탈퇴 확인 체크 검증
         *
         * JSP에서 confirmLeave=Y 또는 checkbox on 값으로 전달할 예정이다.
         */
        String confirmLeave = trim(request.getParameter("confirmLeave"));

        if (!isChecked(confirmLeave)) {
            return buildRedirect("confirmRequired");
        }

        /*
         * 6. 예정/진행 매치 경고 확인 체크 검증
         *
         * 예정/진행 매치 참석 확정이 있는 경우에는
         * 사용자가 경고를 확인했다는 체크가 있어야 탈퇴 처리한다.
         */
        if (leaveInfo.isHasUpcomingMatches()) {
            String confirmMatches = trim(request.getParameter("confirmMatches"));

            if (!isChecked(confirmMatches)) {
                return buildRedirect("matchWarningRequired");
            }
        }

        /*
         * 7. 탈퇴 처리
         */
        try {
            dao.leaveClub(userNum);

            /*
             * 탈퇴 성공 후에는 더 이상 소속 클럽원이 아니므로
             * 탈퇴 화면으로 되돌리지 않고 팀 찾기 페이지로 보낸다.
             */
            request.setAttribute("alertMsg", "클럽 탈퇴가 완료되었습니다. 팀 내 기록은 보존됩니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/team/list.do");
            return "common/alert.jsp";

        } catch (IllegalStateException e) {
            String message = e.getMessage();

            if ("NOT_IN_CLUB".equals(message)) {
                return buildRedirect("notInClub");
            }

            if ("NOT_ACTIVE_MEMBER".equals(message)) {
                return buildRedirect("notActiveMember");
            }

            if ("LEADER_CANNOT_LEAVE".equals(message)) {
                return buildRedirect("leaderCannotLeave");
            }

            if ("ONLY_MEMBER_CAN_LEAVE".equals(message)) {
                return buildRedirect("leaveNotAllowed");
            }

            if ("LEAVE_FAILED".equals(message)) {
                return buildRedirect("leaveFailed");
            }

            e.printStackTrace();
            return buildRedirect("leaveFailed");

        } catch (Exception e) {
            e.printStackTrace();
            return buildRedirect("leaveFailed");
        }
    }

    private boolean isChecked(String value) {
        if (value == null) {
            return false;
        }

        value = value.trim();

        return "Y".equalsIgnoreCase(value)
                || "true".equalsIgnoreCase(value)
                || "on".equalsIgnoreCase(value)
                || "1".equals(value);
    }

    private String buildRedirect(String result) throws Exception {
        StringBuilder sb = new StringBuilder();

        appendParam(sb, "result", result);

        if (sb.length() == 0) {
            return "redirect:/user/team/leave.do";
        }

        return "redirect:/user/team/leave.do?" + sb.toString();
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

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }
}