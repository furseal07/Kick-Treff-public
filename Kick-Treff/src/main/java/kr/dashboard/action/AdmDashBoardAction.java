package kr.dashboard.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.dashboard.dao.AdmDashBoardDAO;
import kr.users.vo.UsersVO;
import kr.util.AuthUtil;

/**
 * 관리자 대시보드 액션
 *
 * URL:  /adm/dashboard.do
 * View: /WEB-INF/views/adm/dashboard.jsp
 *
 * 1단계 고도화:
 * - 더미 데이터 제거
 * - 관리자 권한 체크 추가
 * - 주요 현황 통계/처리 대기/최근 목록을 DAO에서 조회
 */
public class AdmDashBoardAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        HttpSession session = request.getSession(false);
        UsersVO loginUser = null;

        if (session != null && session.getAttribute("loginUser") instanceof UsersVO) {
            loginUser = (UsersVO) session.getAttribute("loginUser");
        }

        if (loginUser == null) {
            return AuthUtil.loginRequired(request);
        }

        // USERS.role: 1=일반, 3=심판, 9=관리자
        if (loginUser.getRole() != 9) {
            request.setAttribute("alertMsg", "관리자만 접근할 수 있습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/main/main.do");
            return "common/alert.jsp";
        }

        AdmDashBoardDAO dao = AdmDashBoardDAO.getInstance();

        int adminUserNum = loginUser.getUser_num() == null
                ? 0
                : loginUser.getUser_num().intValue();

        // 1. Welcome Banner
        request.setAttribute("adminName", dao.getAdminName(adminUserNum));
        request.setAttribute("operatingSinceDate", "2026.04.17");
        request.setAttribute("operatingDays", dao.getOperatingDays());

        // 2. 처리 대기
        request.setAttribute("pendingReportCount", dao.getPendingReportCount());
        request.setAttribute("pendingInquiryCount", dao.getPendingInquiryCount());
        request.setAttribute("overdueRecordCount", dao.getUnrecordedOver48Count());

        // 3. 운영 통계
        request.setAttribute("stats", dao.getStats());

        // 4. 최근 데이터
        request.setAttribute("newUsers", dao.getNewUsers());
        request.setAttribute("recentMatches", dao.getRecentMatches());
        request.setAttribute("notices", dao.getRecentNotices());

        return "adm/dashboard.jsp";
    }
}