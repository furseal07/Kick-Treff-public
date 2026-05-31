package kr.team.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import kr.controller.Action;
import kr.team.dao.ClubDAO;
import kr.team.vo.ClubVO;
import kr.users.dao.UsersDAO;
import kr.util.AuthUtil;

/**
 * LDR-TEAM-04.01  팀장 권한 양도 처리
 *
 * URL  : /user/team/transfer.do  (POST)
 * 성공 : redirect → /user/team/detail.do?club_num=...&transferred=1
 * 실패 : transferForm.jsp (forward, errorMsg)
 *
 * POST 파라미터
 *  - club_num       : 클럽 번호
 *  - targetUserNum  : 새 팀장으로 지정할 팀원 번호
 *  - passwd         : 현재 팀장 비밀번호 (BCrypt 검증)
 *
 * 처리 순서 (LDR-TEAM-04.01)
 *  1. 로그인 + 팀장 권한 체크
 *  2. 대상 팀원 유효성 체크 (본인 제외, 현재 활성 팀원)
 *  3. BCrypt 비밀번호 검증
 *  4. ClubDAO.transferLeader() — 단일 트랜잭션
 *     a. clubs.user_num = newLeaderUserNum
 *     b. 기존 팀장 clubs_member.role = 1 (MEMBER)
 *     c. 신규 팀장 clubs_member.role = 2 (LEADER)
 *     d. 양 사용자에게 알림 INSERT
 *  5. 세션 갱신 (현재 세션 = 기존 팀장)
 *  6. 팀 상세 페이지로 리다이렉트
 */
public class ClubTransferAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

        // ── 1. 로그인 체크 ─────────────────────────────────────────────
        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int userNum = AuthUtil.getLoginUserNum(request);
        if (userNum <= 0) return AuthUtil.loginRequired(request);

        // ── 2. 파라미터 ─────────────────────────────────────────────────
        int    clubNum       = parseInt(request.getParameter("club_num"),      0);
        int    targetUserNum = parseInt(request.getParameter("targetUserNum"), 0);
        String passwd        = trim(request.getParameter("passwd"));

        if (clubNum <= 0) {
            request.setAttribute("alertMsg", "잘못된 요청입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/dashboard.do");
            return "common/alert.jsp";
        }

        // ── 3. 클럽 조회 + 팀장 권한 확인 ──────────────────────────────
        ClubDAO dao  = ClubDAO.getInstance();
        ClubVO  club = dao.getClub(clubNum);

        if (club == null) {
            request.setAttribute("alertMsg", "존재하지 않는 클럽입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/team/list.do");
            return "common/alert.jsp";
        }

        if (!dao.isClubLeader(clubNum, userNum)) {
            request.setAttribute("alertMsg", "팀장만 권한을 양도할 수 있습니다.");
            request.setAttribute("redirectUrl",
                    request.getContextPath() + "/user/team/detail.do?club_num=" + clubNum);
            return "common/alert.jsp";
        }

        // ── 4. 대상 팀원 유효성 체크 ─────────────────────────────────────
        if (targetUserNum <= 0 || targetUserNum == userNum) {
            return backToForm(request, dao, club, clubNum, userNum, "양도할 팀원을 선택하세요.");
        }

        boolean isActiveMember = dao.isActiveMember(clubNum, targetUserNum);
        if (!isActiveMember) {
            return backToForm(request, dao, club, clubNum, userNum, "선택한 팀원이 클럽에 소속되어 있지 않습니다.");
        }

        // ── 5. BCrypt 비밀번호 검증 ──────────────────────────────────────
        UsersDAO usersDao = UsersDAO.getInstance();
        if (!usersDao.verifyPassword(userNum, passwd)) {
            return backToForm(request, dao, club, clubNum, userNum, "비밀번호가 올바르지 않습니다.");
        }

        // ── 6. 권한 양도 (트랜잭션) ─────────────────────────────────────
        try {
            dao.transferLeader(clubNum, userNum, targetUserNum);
        } catch (IllegalStateException e) {
            String msg = "ALREADY_LEADER".equals(e.getMessage())
                    ? "이미 팀장인 팀원입니다."
                    : "권한 양도 중 오류가 발생했습니다. 다시 시도해 주세요.";
            return backToForm(request, dao, club, clubNum, userNum, msg);
        }

        // ── 7. 세션 갱신 (기존 팀장 → 일반 팀원으로) ───────────────────
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.setAttribute("clubRole",     1);
            session.setAttribute("isClubLeader", false);
            // myClubNum 은 유지 (여전히 소속팀은 같음)
        }

        // ── 8. 성공 리다이렉트 ───────────────────────────────────────────
        return "redirect:/user/team/detail.do?club_num=" + clubNum + "&transferred=1";
    }

    // ── 폼으로 되돌아가기 ──────────────────────────────────────────────
    private String backToForm(HttpServletRequest request, ClubDAO dao,
                               ClubVO club, int clubNum, int userNum,
                               String errorMsg) throws Exception {
        request.setAttribute("club",        club);
        request.setAttribute("memberList",  dao.getMembersForTransfer(clubNum, userNum));
        request.setAttribute("memberCount", dao.getClubMemberCount(clubNum) - 1);
        request.setAttribute("errorMsg",    errorMsg);
        return "user/team/transferForm.jsp";
    }

    private String trim(String v) { return v == null ? "" : v.trim(); }

    private int parseInt(String v, int def) {
        try { return (v == null || v.isBlank()) ? def : Integer.parseInt(v.trim()); }
        catch (NumberFormatException e) { return def; }
    }
}