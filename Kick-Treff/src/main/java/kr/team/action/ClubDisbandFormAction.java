package kr.team.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.team.dao.ClubDAO;
import kr.team.vo.ClubVO;
import kr.util.AuthUtil;

/**
 * LDR-TEAM-03  클럽 해체 확인 폼 진입
 *
 * URL  : /user/team/disbandForm.do?club_num=...  (GET)
 * View : user/team/disbandConfirm.jsp
 *
 * request attribute
 *  - club         : ClubVO (클럽 정보)
 *  - memberCount  : int    (현재 활성 팀원 수)
 *  - activeMatchCount : int (취소될 진행중+매칭완료 매치 수)
 */
public class ClubDisbandFormAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        // ── 1. 로그인 체크 ─────────────────────────────────────────────
        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int userNum = AuthUtil.getLoginUserNum(request);
        if (userNum <= 0) return AuthUtil.loginRequired(request);

        // ── 2. club_num 파싱 ────────────────────────────────────────────
        int clubNum = parseInt(request.getParameter("club_num"), 0);

        ClubDAO dao = ClubDAO.getInstance();

        if (clubNum <= 0) {
            clubNum = dao.getMyActiveClubNum(userNum);
        }

        if (clubNum <= 0) {
            request.setAttribute("alertMsg", "소속된 클럽이 없습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/team/list.do");
            return "common/alert.jsp";
        }

        // ── 3. 클럽 조회 ────────────────────────────────────────────────
        ClubVO club = dao.getClub(clubNum);

        if (club == null) {
            request.setAttribute("alertMsg", "존재하지 않는 클럽입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/team/list.do");
            return "common/alert.jsp";
        }

        // ── 4. 팀장 권한 체크 ───────────────────────────────────────────
        if (!dao.isClubLeader(clubNum, userNum)) {
            request.setAttribute("alertMsg", "클럽 해체는 팀장만 가능합니다.");
            request.setAttribute("redirectUrl",
                    request.getContextPath() + "/user/team/detail.do?club_num=" + clubNum);
            return "common/alert.jsp";
        }

        // ── 5. 현황 수치 조회 (JSP 경고 안내용) ────────────────────────
        int memberCount     = dao.getClubMemberCount(clubNum);
        int activeMatchCount = dao.getActiveMatchCount(clubNum);  // 추가 메서드

        request.setAttribute("club",            club);
        request.setAttribute("memberCount",     memberCount);
        request.setAttribute("activeMatchCount", activeMatchCount);

        return "user/team/disbandConfirm.jsp";
    }

    private int parseInt(String v, int def) {
        try { return (v == null || v.isBlank()) ? def : Integer.parseInt(v.trim()); }
        catch (NumberFormatException e) { return def; }
    }
}