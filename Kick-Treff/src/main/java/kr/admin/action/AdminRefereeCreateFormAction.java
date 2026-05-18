package kr.admin.action;

import java.sql.Date;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.admin.dao.AdminRefereeAccountDAO;
import kr.admin.vo.AdminRefereeAccountVO;
import kr.controller.Action;
import kr.users.vo.UsersVO;
import kr.util.AuthUtil;

public class AdminRefereeCreateFormAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
        String authView = checkAdmin(request);
        if (authView != null) return authView;

        long selectedStadiumNum = parseLong(request.getParameter("stadium_num"), 0);

        AdminRefereeAccountVO referee = new AdminRefereeAccountVO();
        referee.setGender(1);
        referee.setBirthDate(Date.valueOf("1990-01-01"));
        referee.setZipcode("00000");
        referee.setAddressBasic("관리자 생성 심판 계정");
        referee.setAddressDetail("심판 경력 0년");
        referee.setProfileImage("/uploads/profile/default-ref.png");

        AdminRefereeAccountDAO dao = AdminRefereeAccountDAO.getInstance();

        request.setAttribute("referee", referee);
        request.setAttribute("stadiumOptions", dao.getStadiumOptions());
        request.setAttribute("selectedStadiumNum", selectedStadiumNum);

        return "adm/refereeCreateForm.jsp";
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