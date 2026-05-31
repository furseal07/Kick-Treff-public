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
 * LDR-TEAM-03.01  클럽 해체 처리
 *
 * URL  : /user/team/disband.do  (POST)
 * 성공 : redirect → /main/main.do
 * 실패 : disbandConfirm.jsp (forward, errorMsg attribute)
 *
 * POST 파라미터
 *  - club_num    : 해체할 클럽 번호
 *  - passwd      : 팀장 비밀번호 (BCrypt 검증)
 *  - confirmName : 클럽명 재입력 (JS 에서도 막지만 서버에서도 검증)
 *
 * 처리 순서 (LDR-TEAM-03.01)
 *  1. 로그인 + 팀장 권한 체크
 *  2. 비밀번호 BCrypt 검증
 *  3. 클럽명 재입력 일치 검증
 *  4. ClubDAO.disbandClub() — 단일 트랜잭션
 *     a. clubs.status = 3 (DISBANDED)
 *     b. clubs_member.status = 2 (전원 탈퇴)
 *     c. matches.status = 4 (진행중·매칭완료 매치 취소)
 *     d. 취소 매치 상대팀 팀원에게 알림 INSERT
 *     e. 해체 클럽 팀원 전원에게 알림 INSERT
 *  5. 세션 클럽 정보 제거
 *  6. /main/main.do 리다이렉트
 */
public class ClubDisbandAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

        // ── 1. 로그인 체크 ─────────────────────────────────────────────
        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int userNum = AuthUtil.getLoginUserNum(request);
        if (userNum <= 0) return AuthUtil.loginRequired(request);

        // ── 2. 파라미터 수집 ────────────────────────────────────────────
        int    clubNum     = parseInt(request.getParameter("club_num"), 0);
        String passwd      = trim(request.getParameter("passwd"));
        String confirmName = trim(request.getParameter("confirmName"));

        // club_num 기본 검증
        if (clubNum <= 0) {
            request.setAttribute("alertMsg", "잘못된 요청입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/dashboard.do");
            return "common/alert.jsp";
        }

        // ── 3. 클럽 조회 및 팀장 권한 확인 ─────────────────────────────
        ClubDAO dao = ClubDAO.getInstance();
        ClubVO  club = dao.getClub(clubNum);

        if (club == null) {
            request.setAttribute("alertMsg", "존재하지 않는 클럽입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/team/list.do");
            return "common/alert.jsp";
        }

        if (!dao.isClubLeader(clubNum, userNum)) {
            request.setAttribute("alertMsg", "클럽 해체는 팀장만 가능합니다.");
            request.setAttribute("redirectUrl",
                    request.getContextPath() + "/user/team/detail.do?club_num=" + clubNum);
            return "common/alert.jsp";
        }

        // ── 4. 클럽명 재입력 검증 ───────────────────────────────────────
        if (!club.getName().equals(confirmName)) {
            return backToForm(request, club, dao, clubNum, "클럽명이 일치하지 않습니다. 정확히 입력해 주세요.");
        }

        // ── 5. 비밀번호 BCrypt 검증 ─────────────────────────────────────
        UsersDAO usersDao = UsersDAO.getInstance();
        boolean  pwOk     = usersDao.verifyPassword(userNum, passwd);

        if (!pwOk) {
            return backToForm(request, club, dao, clubNum, "비밀번호가 올바르지 않습니다.");
        }

        // ── 6. 해체 처리 (트랜잭션) ─────────────────────────────────────
        try {
            dao.disbandClub(clubNum, userNum);
        } catch (IllegalStateException e) {
            if ("ALREADY_DISBANDED".equals(e.getMessage())) {
                request.setAttribute("alertMsg", "이미 해체된 클럽입니다.");
                request.setAttribute("redirectUrl", request.getContextPath() + "/user/team/list.do");
                return "common/alert.jsp";
            }
            throw e;
        }

        // ── 7. 세션 클럽 정보 제거 ──────────────────────────────────────
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.removeAttribute("myClubNum");
            session.removeAttribute("clubRole");
            session.removeAttribute("isClubLeader");
        }

        // ── 8. 메인으로 이동 + 성공 플래그 ─────────────────────────────
        return "redirect:/main/main.do?disbanded=1";
    }

    // ── 폼으로 되돌아가기 (현황 수치 다시 세팅) ──────────────────────────
    private String backToForm(HttpServletRequest request, ClubVO club,
                               ClubDAO dao, int clubNum, String errorMsg) throws Exception {
        int memberCount      = dao.getClubMemberCount(clubNum);
        int activeMatchCount = dao.getActiveMatchCount(clubNum);

        request.setAttribute("club",             club);
        request.setAttribute("memberCount",      memberCount);
        request.setAttribute("activeMatchCount", activeMatchCount);
        request.setAttribute("errorMsg",         errorMsg);

        return "user/team/disbandConfirm.jsp";
    }

    private String trim(String v) { return v == null ? "" : v.trim(); }

    private int parseInt(String v, int def) {
        try { return (v == null || v.isBlank()) ? def : Integer.parseInt(v.trim()); }
        catch (NumberFormatException e) { return def; }
    }
}