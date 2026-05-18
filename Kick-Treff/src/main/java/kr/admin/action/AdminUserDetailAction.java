package kr.admin.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.admin.dao.AdminUserDAO;
import kr.admin.vo.AdminUserVO;
import kr.controller.Action;
import kr.users.vo.UsersVO;
import kr.util.AuthUtil;

public class AdminUserDetailAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
        String authView = checkAdmin(request);
        if (authView != null) return authView;

        long userNum = parseLong(request.getParameter("user_num"), 0);

        if (userNum <= 0) {
            request.setAttribute("alertMsg", "올바르지 않은 회원 번호입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/user/list.do");
            return "common/alert.jsp";
        }

        AdminUserDAO dao = AdminUserDAO.getInstance();
        AdminUserVO member = dao.getUserDetail(userNum);

        if (member == null) {
            request.setAttribute("alertMsg", "회원 정보를 찾을 수 없습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/user/list.do");
            return "common/alert.jsp";
        }

        request.setAttribute("member", member);

        return "adm/userDetail.jsp";
    }

    private String checkAdmin(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        UsersVO loginUser = null;

        if (session != null && session.getAttribute("loginUser") instanceof UsersVO) {
            loginUser = (UsersVO) session.getAttribute("loginUser");
        }

        if (loginUser == null) {
            return AuthUtil.loginRequired(request);
        }

        if (loginUser.getRole() != 9) {
            request.setAttribute("alertMsg", "관리자만 접근할 수 있습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/main/main.do");
            return "common/alert.jsp";
        }

        return null;
    }

    private long parseLong(String value, long defaultValue) {
        try {
            return Long.parseLong(value);
        } catch (Exception e) {
            return defaultValue;
        }
    }
}