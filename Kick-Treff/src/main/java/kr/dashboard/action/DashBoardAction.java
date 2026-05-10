package kr.dashboard.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import kr.controller.Action;
import kr.dashboard.dao.DashBoardDAO;
import kr.dashboard.vo.DashBoardVO;
import kr.util.AuthUtil;

public class DashBoardAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int userNum = AuthUtil.getLoginUserNum(request);

        if (userNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        DashBoardVO dashboard = DashBoardDAO.getInstance().getDashboard(userNum);

        HttpSession session = request.getSession(false);

        if (session != null) {
            if (dashboard.getMyClub() != null && dashboard.getMyClub().getClubNum() > 0) {
                session.setAttribute("myClubNum", dashboard.getMyClub().getClubNum());
            } else {
                session.removeAttribute("myClubNum");
            }
        }

        request.setAttribute("dashboard", dashboard);

        return "user/dashboard.jsp";
    }
}