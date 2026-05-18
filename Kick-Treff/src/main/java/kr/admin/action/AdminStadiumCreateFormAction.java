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

public class AdminStadiumCreateFormAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
        String authView = checkAdmin(request);
        if (authView != null) return authView;

        AdminStadiumDAO dao = AdminStadiumDAO.getInstance();
        List<AdminRefereeVO> refereeList = dao.getActiveRefereeList();

        AdminStadiumVO stadium = new AdminStadiumVO();
        stadium.setStatus(1);
        stadium.setSportType(2);
        stadium.setOpenTime(9);
        stadium.setCloseTime(23);
        stadium.setFee(80000);
        stadium.setPhoto("/uploads/stadium/default-stadium.jpg");

        request.setAttribute("mode", "create");
        request.setAttribute("formAction", request.getContextPath() + "/adm/stadium/create.do");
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
}