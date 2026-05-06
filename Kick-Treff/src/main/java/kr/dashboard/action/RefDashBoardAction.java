package kr.dashboard.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.dashboard.dao.RefDashBoardDAO;
import kr.dashboard.vo.RefDashBoardVO;

/**
 * 심판 대시보드 액션
 *
 * URL:  /ref/dashboard.do
 * View: /WEB-INF/views/ref/dashboard.jsp
 *
 * TODO: 로그인 세션에서 user_num + role 체크. 지금은 2로 하드코딩.
 */
public class RefDashBoardAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        // TODO: 세션 + 권한 체크
        // HttpSession session = request.getSession();
        // Integer userNum = (Integer) session.getAttribute("user_num");
        // Integer role    = (Integer) session.getAttribute("role");
        // if (userNum == null) return "redirect:/member/loginForm.do";
        // if (role == null || role != 3) return "redirect:/com/main.do"; // 심판 아니면 차단

        // 깡통 단계: 하드코딩 (심판 user_num=2 가정)
        int refUserNum = 98;

        RefDashBoardDAO dao = RefDashBoardDAO.getInstance();
        RefDashBoardVO dashboard = dao.getDashboard(refUserNum);

        request.setAttribute("dashboard", dashboard);
        return "ref/dashboard.jsp";
    }
}