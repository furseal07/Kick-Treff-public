package kr.cs.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.cs.dao.ReportDAO;
import kr.users.vo.UsersVO;
import kr.util.AuthUtil;

public class AdminReportProcessAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
        request.setCharacterEncoding("UTF-8");

        String authView = checkAdmin(request);
        if (authView != null) return authView;

        long reportNum = parseLong(request.getParameter("report_num"), 0);
        int processStatus = parseInt(request.getParameter("processStatus"), 0);
        int sanctionDays = parseInt(request.getParameter("sanctionDays"), 0);
        String responseText = request.getParameter("response");

        if (responseText != null) {
            responseText = responseText.trim();
        }

        if (reportNum <= 0) {
            request.setAttribute("alertMsg", "올바르지 않은 신고 번호입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/report/list.do");
            return "common/alert.jsp";
        }

        if (processStatus != 2 && processStatus != 3) {
            request.setAttribute("alertMsg", "처리 결과를 선택해주세요.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/report/detail.do?report_num=" + reportNum);
            return "common/alert.jsp";
        }

        if (responseText == null || responseText.length() == 0) {
            request.setAttribute("alertMsg", "처리 메모를 입력해주세요.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/report/detail.do?report_num=" + reportNum);
            return "common/alert.jsp";
        }

        if (!(sanctionDays == 0 || sanctionDays == 7 || sanctionDays == 30 || sanctionDays == 9999)) {
            sanctionDays = 0;
        }

        // 반려 처리에서는 회원 제재를 적용하지 않는다.
        if (processStatus == 3) {
            sanctionDays = 0;
        }

        try {
        ReportDAO dao = ReportDAO.getInstance();
        dao.processReport(reportNum, processStatus, responseText, sanctionDays);

        request.setAttribute("alertMsg", "신고 처리가 저장되었습니다.");
        request.setAttribute("redirectUrl", request.getContextPath() + "/adm/report/detail.do?report_num=" + reportNum);

        return "common/alert.jsp";
        }
        catch(IllegalStateException e)
        {
        	if ("ALREADY_PROCESSED".equals(e.getMessage())) {
                request.setAttribute("alertMsg", "이미 처리된 신고입니다.");
            } else if ("NOT_FOUND".equals(e.getMessage())) {
                request.setAttribute("alertMsg", "신고 정보를 찾을 수 없습니다.");
            } else {
                request.setAttribute("alertMsg", "신고 처리 중 오류가 발생했습니다.");
            }
            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/report/detail.do?report_num=" + reportNum);
            return "common/alert.jsp";
        }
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

    private int parseInt(String value, int defaultValue) {
        try {
            return Integer.parseInt(value);
        } catch (Exception e) {
            return defaultValue;
        }
    }
}