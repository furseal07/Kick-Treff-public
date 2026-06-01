package kr.team.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.team.dao.ClubDAO;
import kr.team.vo.ClubVO;
import kr.util.AuthUtil;

/**
 * LDR-TEAM-02.01 팀 정보 수정 화면 진입
 *
 * URL  : /user/team/updateForm.do?club_num=...
 * View : user/team/updateForm.jsp
 *
 * 권한 규칙
 *  - 로그인 필수
 *  - 해당 클럽의 팀장(clubs.user_num == loginUser)만 접근 가능
 *  - 비팀장이 접근 시 "권한이 없습니다" 알림 후 상세 페이지로 리다이렉트
 */
public class ClubUpdateFormAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        // ── 1. 로그인 체크 ───────────────────────────────────────────────
        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int userNum = AuthUtil.getLoginUserNum(request);
        if (userNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        // ── 2. club_num 파라미터 파싱 ────────────────────────────────────
        int clubNum = parseInt(request.getParameter("club_num"), 0);

        if (clubNum <= 0) {
            // club_num이 없으면 내 소속 클럽으로 자동 이동
            ClubDAO dao = ClubDAO.getInstance();
            int myClubNum = dao.getMyActiveClubNum(userNum);

            if (myClubNum <= 0) {
                request.setAttribute("alertMsg", "소속된 클럽이 없습니다.");
                request.setAttribute("redirectUrl", request.getContextPath() + "/user/team/list.do");
                return "common/alert.jsp";
            }

            clubNum = myClubNum;
        }

        // ── 3. 클럽 조회 ─────────────────────────────────────────────────
        ClubDAO dao = ClubDAO.getInstance();
        ClubVO club = dao.getClub(clubNum);

        if (club == null) {
            request.setAttribute("alertMsg", "존재하지 않는 클럽입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/team/list.do");
            return "common/alert.jsp";
        }

        // ── 4. 팀장 권한 체크 (LDR-TEAM-02.01 조건 1) ───────────────────
        if (!dao.isClubLeader(clubNum, userNum)) {
            request.setAttribute("alertMsg", "팀 정보 수정은 팀장만 가능합니다.");
            request.setAttribute("redirectUrl",
                    request.getContextPath() + "/user/team/detail.do?club_num=" + clubNum);
            return "common/alert.jsp";
        }

        // ── 5. 현재 멤버 수 조회 (최대 인원 하한 계산용) ────────────────
        int memberCount = dao.getClubMemberCount(clubNum);

        request.setAttribute("club", club);
        request.setAttribute("memberCount", memberCount);

        return "user/team/updateForm.jsp";
    }

    // ── 내부 유틸 ────────────────────────────────────────────────────────

    private int parseInt(String value, int defaultValue) {
        try {
            if (value == null || value.trim().isEmpty()) return defaultValue;
            return Integer.parseInt(value.trim());
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }
}