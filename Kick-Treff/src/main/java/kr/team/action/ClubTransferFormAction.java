package kr.team.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.team.dao.ClubDAO;
import kr.team.vo.ClubMemberBriefVO;
import kr.team.vo.ClubVO;
import kr.util.AuthUtil;

/**
 * LDR-TEAM-04.01  팀장 권한 양도 폼 진입
 *
 * URL  : /user/team/transferForm.do?club_num=...  (GET)
 * View : user/team/transferForm.jsp
 *
 * request attributes
 *  - club        : ClubVO
 *  - memberList  : List<ClubMemberBriefVO>  (본인 제외 활성 팀원)
 *  - memberCount : int  (본인 제외 팀원 수 = memberList.size)
 *
 * 팀원 없음 → transferForm.jsp 에서 분기 처리 (양도 불가 안내)
 */
public class ClubTransferFormAction implements Action {
 
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        // ── 1. 로그인 체크 ─────────────────────────────────────────────
        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int userNum = AuthUtil.getLoginUserNum(request);
        if (userNum <= 0) return AuthUtil.loginRequired(request);

        // ── 2. club_num 파싱 ────────────────────────────────────────────
        ClubDAO dao = ClubDAO.getInstance();
        int clubNum = parseInt(request.getParameter("club_num"), 0);
        if (clubNum <= 0) clubNum = dao.getMyActiveClubNum(userNum);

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
            request.setAttribute("alertMsg", "팀장만 권한을 양도할 수 있습니다.");
            request.setAttribute("redirectUrl",
                    request.getContextPath() + "/user/team/detail.do?club_num=" + clubNum);
            return "common/alert.jsp";
        }

        // ── 5. 양도 가능 팀원 목록 조회 (본인 제외, 활성 팀원만) ─────────
        List<ClubMemberBriefVO> memberList = dao.getMembersForTransfer(clubNum, userNum);

        request.setAttribute("club",        club);
        request.setAttribute("memberList",  memberList);
        request.setAttribute("memberCount", memberList.size());

        return "user/team/transferForm.jsp";
    }

    private int parseInt(String v, int def) {
        try { return (v == null || v.isBlank()) ? def : Integer.parseInt(v.trim()); }
        catch (NumberFormatException e) { return def; }
    }
}