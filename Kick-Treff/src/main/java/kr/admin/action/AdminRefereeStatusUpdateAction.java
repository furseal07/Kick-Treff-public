package kr.admin.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.admin.dao.AdminRefereeAccountDAO;
import kr.controller.Action;
import kr.users.vo.UsersVO;
import kr.util.AuthUtil;

public class AdminRefereeStatusUpdateAction implements Action {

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

        long refereeUserNum = parseLong(request.getParameter("user_num"), 0);
        int status = parseInt(request.getParameter("status"), 0);
        String reason = request.getParameter("reason");

        if (reason != null) {
            reason = reason.trim();
        }

        if (refereeUserNum <= 0) {
            request.setAttribute("alertMsg", "올바르지 않은 심판 번호입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/referee/list.do");
            return "common/alert.jsp";
        }

        if (!(status == 1 || status == 2 || status == 3)) {
            request.setAttribute("alertMsg", "변경할 상태를 선택해주세요.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/referee/list.do");
            return "common/alert.jsp";
        }

        if (reason == null || reason.length() == 0) {
            request.setAttribute("alertMsg", "상태 변경 사유를 입력해주세요.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/referee/list.do");
            return "common/alert.jsp";
        }

        if (reason.length() > 200) {
            request.setAttribute("alertMsg", "상태 변경 사유는 200자 이내로 입력해주세요.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/referee/list.do");
            return "common/alert.jsp";
        }

        try {
            AdminRefereeAccountDAO dao = AdminRefereeAccountDAO.getInstance();
            dao.updateRefereeStatus(refereeUserNum, status, reason);

        } catch (IllegalStateException e) {
            if ("ACTIVE_MATCH_EXISTS".equals(e.getMessage())) {
                request.setAttribute("alertMsg", "이 심판에게 모집중/확정 상태의 미래 경기가 있습니다. 먼저 구장 정보 수정에서 담당 심판을 다른 REF로 재배정해주세요.");
            } else if ("CANNOT_RESTORE_DELETED".equals(e.getMessage())) {
                request.setAttribute("alertMsg", "DELETED 처리된 심판 계정은 개인정보가 마스킹되어 복구할 수 없습니다.");
            } else if ("NOT_FOUND".equals(e.getMessage())) {
                request.setAttribute("alertMsg", "심판 계정을 찾을 수 없습니다.");
            } else {
                request.setAttribute("alertMsg", "심판 상태 변경 중 오류가 발생했습니다.");
            }

            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/referee/list.do");
            return "common/alert.jsp";
        }

        request.setAttribute("alertMsg", "심판 계정 상태가 변경되었습니다.");
        request.setAttribute("redirectUrl", request.getContextPath() + "/adm/referee/list.do");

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