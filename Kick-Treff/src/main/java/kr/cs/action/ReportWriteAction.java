package kr.cs.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import kr.controller.Action;
import kr.cs.dao.ReportDAO;
import kr.cs.vo.ReportTargetVO;
import kr.users.vo.UsersVO;
import kr.util.AuthUtil;

public class ReportWriteAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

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

        String reasonCode = nvl(request.getParameter("reasonCode"));
        String reasonDetail = nvl(request.getParameter("reasonDetail"));

        if (targetType.length() == 0 || targetId <= 0) {
            request.setAttribute("alertMsg", "신고 대상 정보가 올바르지 않습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/com/community/list.do");
            return "common/alert.jsp";
        }

        if (reasonCode.length() == 0) {
            request.setAttribute("alertMsg", "신고 사유를 선택해주세요.");
            request.setAttribute("redirectUrl", request.getContextPath()
                    + "/com/report/writeForm.do?targetType=" + targetType + "&targetId=" + targetId);
            return "common/alert.jsp";
        }

        if (reasonDetail.length() > 500) {
            request.setAttribute("alertMsg", "상세 내용은 500자 이내로 입력해주세요.");
            request.setAttribute("redirectUrl", request.getContextPath()
                    + "/com/report/writeForm.do?targetType=" + targetType + "&targetId=" + targetId);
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

        if (dao.hasPendingReport(loginUserNum, target.getReportType(),
                target.getTargetUserNum(), target.getTargetRefId())) {

            request.setAttribute("alertMsg", "이미 접수된 신고가 있습니다. 관리자 처리를 기다려주세요.");
            request.setAttribute("redirectUrl", request.getContextPath() + target.getReturnUrl());
            return "common/alert.jsp";
        }

        String fullReason = buildReason(reasonCode, reasonDetail, target);

        dao.insertReport(
                loginUserNum,
                target.getTargetUserNum(),
                target.getTargetRefId(),
                target.getReportType(),
                fullReason
        );

        request.setAttribute("alertMsg", "신고가 접수되었습니다. 관리자가 확인 후 처리합니다.");
        request.setAttribute("redirectUrl", request.getContextPath() + target.getReturnUrl());

        return "common/alert.jsp";
    }

    private String buildReason(String reasonCode, String reasonDetail, ReportTargetVO target) {
        String reasonLabel = getReasonLabel(reasonCode);

        StringBuilder sb = new StringBuilder();

        sb.append("[").append(reasonLabel).append("]");

        if (reasonDetail != null && reasonDetail.trim().length() > 0) {
            sb.append(" ").append(reasonDetail.trim());
        }

        sb.append("\n\n");
        sb.append("[신고 대상]\n");
        sb.append("- 유형: ").append(target.getReportTypeLabel()).append("\n");
        sb.append("- 대상번호: ").append(target.getTargetRefId()).append("\n");
        sb.append("- 작성자: ").append(target.getTargetNickname()).append("\n");

        if (target.getTitle() != null) {
            sb.append("- 제목: ").append(target.getTitle()).append("\n");
        }

        if (target.getContent() != null) {
            String content = target.getContent();

            if (content.length() > 300) {
                content = content.substring(0, 300) + "...";
            }

            sb.append("- 내용 일부: ").append(content).append("\n");
        }

        String result = sb.toString();

        if (result.length() > 3900) {
            result = result.substring(0, 3900);
        }

        return result;
    }

    private String getReasonLabel(String reasonCode) {
        if ("abuse".equals(reasonCode)) return "욕설/비방";
        if ("spam".equals(reasonCode)) return "스팸/광고";
        if ("adult".equals(reasonCode)) return "음란물";
        if ("false".equals(reasonCode)) return "허위 정보";
        if ("noshow".equals(reasonCode)) return "노쇼";
        if ("manner".equals(reasonCode)) return "매너 불량";
        return "기타";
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