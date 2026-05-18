package kr.admin.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.admin.dao.AdminStadiumDAO;
import kr.admin.vo.AdminRefereeVO;
import kr.admin.vo.AdminStadiumVO;
import kr.controller.Action;
import kr.users.vo.UsersVO;
import kr.util.AuthUtil;

public class AdminStadiumUpdateFormAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
        String authView = checkAdmin(request);
        if (authView != null) return authView;

        long stadiumNum = parseLong(request.getParameter("stadium_num"), 0);

        if (stadiumNum <= 0) {
            request.setAttribute("alertMsg", "올바르지 않은 구장 번호입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/stadium/list.do");
            return "common/alert.jsp";
        }

        AdminStadiumDAO dao = AdminStadiumDAO.getInstance();
        AdminStadiumVO stadium = dao.getStadium(stadiumNum);

        if (stadium == null) {
            request.setAttribute("alertMsg", "구장 정보를 찾을 수 없습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/stadium/list.do");
            return "common/alert.jsp";
        }

        List<AdminRefereeVO> refereeList = dao.getActiveRefereeList();

        request.setAttribute("mode", "update");
        request.setAttribute("formAction", request.getContextPath() + "/adm/stadium/update.do");
        request.setAttribute("stadium", stadium);
        request.setAttribute("refereeList", refereeList);

        return "adm/stadiumForm.jsp";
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