package kr.admin.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.admin.dao.AdminUserDAO;
import kr.controller.Action;
import kr.users.vo.UsersVO;
import kr.util.AuthUtil;

public class AdminUserStatusUpdateAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
        request.setCharacterEncoding("UTF-8");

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

        long targetUserNum = parseLong(request.getParameter("user_num"), 0);
        int newStatus = parseInt(request.getParameter("status"), 0);
        int suspensionDays = parseInt(request.getParameter("suspensionDays"), 7);
        String reason = request.getParameter("reason");

        if (reason != null) {
            reason = reason.trim();
        }

        if (targetUserNum <= 0) {
            request.setAttribute("alertMsg", "올바르지 않은 회원 번호입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/user/list.do");
            return "common/alert.jsp";
        }

        if (!(newStatus == 1 || newStatus == 2 || newStatus == 3)) {
            request.setAttribute("alertMsg", "변경할 상태를 선택해주세요.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/user/detail.do?user_num=" + targetUserNum);
            return "common/alert.jsp";
        }

        if (reason == null || reason.length() == 0) {
            request.setAttribute("alertMsg", "상태 변경 사유를 입력해주세요.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/user/detail.do?user_num=" + targetUserNum);
            return "common/alert.jsp";
        }

        if (reason.length() > 200) {
            request.setAttribute("alertMsg", "상태 변경 사유는 200자 이내로 입력해주세요.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/user/detail.do?user_num=" + targetUserNum);
            return "common/alert.jsp";
        }

        if (!(suspensionDays == 7 || suspensionDays == 30 || suspensionDays == 9999)) {
            suspensionDays = 7;
        }

        if (newStatus != 2) {
            suspensionDays = 0;
        }

        try {
            long adminUserNum = loginUser.getUser_num() == null ? 0 : loginUser.getUser_num();

            AdminUserDAO dao = AdminUserDAO.getInstance();
            dao.updateUserStatus(adminUserNum, targetUserNum, newStatus, suspensionDays, reason);

        } catch (IllegalStateException e) {
            if ("ADMIN_PROTECTED".equals(e.getMessage())) {
                request.setAttribute("alertMsg", "관리자 계정은 화면에서 상태를 변경할 수 없습니다.");
            } else if ("NOT_FOUND".equals(e.getMessage())) {
                request.setAttribute("alertMsg", "회원 정보를 찾을 수 없습니다.");
            } else {
                request.setAttribute("alertMsg", "회원 상태 변경 중 오류가 발생했습니다.");
            }

            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/user/detail.do?user_num=" + targetUserNum);
            return "common/alert.jsp";
        }

        request.setAttribute("alertMsg", "회원 상태가 변경되었습니다.");
        request.setAttribute("redirectUrl", request.getContextPath() + "/adm/user/detail.do?user_num=" + targetUserNum);

        return "common/alert.jsp";
    }

    private long parseLong(String value, long defaultValue) {
        try {
            return Long.parseLong(value);
        } catch (Exception e) {
            return defaultValue;
        }
    }

    private int parseInt(String value, int defaultValue) {
        try {
            return Integer.parseInt(value);
        } catch (Exception e) {
            return defaultValue;
        }
    }
}