package kr.cs.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import kr.controller.Action;
import kr.cs.dao.ReportDAO;
import kr.cs.vo.ReportTargetVO;
import kr.users.vo.UsersVO;
import kr.util.AuthUtil;

public class ReportWriteFormAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        int loginUserNum = AuthUtil.getLoginUserNum(request);

        if (loginUserNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        if (isReferee(request)) {
            request.setAttribute("alertMsg", "심판 계정은 신고 기능을 사용할 수 없습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/com/community/list.do");
            return "common/alert.jsp";
        }

        String targetType = nvl(request.getParameter("targetType"));
        long targetId = parseLong(request.getParameter("targetId"), 0);

        if (targetType.length() == 0 || targetId <= 0) {
            request.setAttribute("alertMsg", "신고 대상 정보가 올바르지 않습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/com/community/list.do");
            return "common/alert.jsp";
        }

        ReportDAO dao = ReportDAO.getInstance();
        ReportTargetVO target = dao.getReportTarget(targetType, targetId);

        if (target == null) {
            request.setAttribute("alertMsg", "신고 대상을 찾을 수 없습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/com/community/list.do");
            return "common/alert.jsp";
        }

        if (target.getTargetUserNum() == loginUserNum) {
            request.setAttribute("alertMsg", "본인이 작성한 대상은 신고할 수 없습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + target.getReturnUrl());
            return "common/alert.jsp";
        }

        request.setAttribute("target", target);

        return "report/reportWriteForm.jsp";
    }

    private boolean isReferee(HttpServletRequest request) {
        HttpSession session = request.getSession(false);

        if (session == null) {
            return false;
        }

        Object loginUser = session.getAttribute("loginUser");

        if (loginUser instanceof UsersVO) {
            return ((UsersVO) loginUser).getRole() == 3;
        }

        return false;
    }

    private String nvl(String value) {
        return value == null ? "" : value.trim();
    }

    private long parseLong(String value, long defaultValue) {
        try {
            if (value == null || value.trim().length() == 0) {
                return defaultValue;
            }

            return Long.parseLong(value.trim());

        } catch (Exception e) {
            return defaultValue;
        }
    }
}