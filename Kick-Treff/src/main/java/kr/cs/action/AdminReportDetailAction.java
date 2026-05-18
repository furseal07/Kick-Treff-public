package kr.cs.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.cs.dao.ReportDAO;
import kr.cs.vo.ReportVO;
import kr.users.vo.UsersVO;
import kr.util.AuthUtil;

public class AdminReportDetailAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
        String authView = checkAdmin(request);
        if (authView != null) return authView;

        long reportNum = parseLong(request.getParameter("report_num"), 0);

        if (reportNum <= 0) {
            request.setAttribute("alertMsg", "올바르지 않은 신고 번호입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/report/list.do");
            return "common/alert.jsp";
        }

        ReportDAO dao = ReportDAO.getInstance();
        ReportVO report = dao.getReport(reportNum);

        if (report == null) {
            request.setAttribute("alertMsg", "신고 정보를 찾을 수 없습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/report/list.do");
            return "common/alert.jsp";
        }

        request.setAttribute("report", report);

        return "report/adminReportDetail.jsp";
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