package kr.dashboard.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.dashboard.dao.RefDashBoardDAO;
import kr.dashboard.vo.RefDashBoardVO;
import kr.users.vo.UsersVO;
import kr.util.AuthUtil;

/**
 * 심판 메인 대시보드 액션
 *
 * URL:  /ref/dashboard.do
 * View: /WEB-INF/views/ref/dashboard.jsp
 */
public class RefDashBoardAction implements Action {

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

        if (loginUser.getRole() != 3) {
            request.setAttribute("alertMsg", "심판 계정만 접근할 수 있습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/main/main.do");
            return "common/alert.jsp";
        }

        if (loginUser.getStatus() != 1) {
            request.setAttribute("alertMsg", "정상 이용 상태의 심판 계정만 접근할 수 있습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/users/logoutUser.do");
            return "common/alert.jsp";
        }

        long refUserNum = loginUser.getUser_num() == null ? 0 : loginUser.getUser_num();

        RefDashBoardDAO dao = RefDashBoardDAO.getInstance();
        RefDashBoardVO dashboard = dao.getDashboard(refUserNum);

        request.setAttribute("dashboard", dashboard);

        // 사이드바 배지용
        request.setAttribute("assignedCount", dashboard.getWeekConfirmedCount());
        request.setAttribute("pendingRecordCount", dashboard.getPendingRecordCount());

        return "ref/dashboard.jsp";
    }
}