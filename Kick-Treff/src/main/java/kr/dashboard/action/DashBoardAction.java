package kr.dashboard.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import kr.controller.Action;
import kr.dashboard.dao.DashBoardDAO;
import kr.dashboard.vo.DashBoardVO;
import kr.util.AuthUtil;
import kr.chat.dao.ChatDAO;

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

        if (dashboard == null) {
            request.setAttribute("alertMsg", "회원 정보를 찾을 수 없습니다. 다시 로그인해주세요.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/users/loginUserForm.do");
            return "common/alert.jsp";
        }
        
        HttpSession session = request.getSession(false);

        if (session != null) {
            if (dashboard.getMyClub() != null && dashboard.getMyClub().getClubNum() > 0) {
                session.setAttribute("myClubNum", dashboard.getMyClub().getClubNum());
            } else {
                session.removeAttribute("myClubNum");
            }

            // 사이드바 채팅 뱃지용 미읽음 메시지 수
            session.setAttribute(
                    "unreadChatCount",
                    ChatDAO.getInstance().getUnreadMessageCount(userNum)
            );
        }

        request.setAttribute("dashboard", dashboard);

        return "user/dashboard.jsp";
    }
}