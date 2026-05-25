package kr.cs.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.cs.dao.InquiryDAO;
import kr.cs.vo.InquiryVO;
import kr.util.AuthUtil;

public class MyInquiryDeleteAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        int user_num = AuthUtil.getLoginUserNum(request);

        if (user_num <= 0) {
            return AuthUtil.loginRequired(request);
        }

        long inquiry_num = parseLong(request.getParameter("inquiry_num"), 0);

        if (inquiry_num <= 0) {
            request.setAttribute("alertMsg", "올바르지 않은 문의 번호입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/com/inquiry/inquiryList.do");
            return "common/alert.jsp";
        }

        InquiryDAO dao = InquiryDAO.getInstance();
        InquiryVO inquiry = dao.getInquiry(inquiry_num);

        if (inquiry == null || inquiry.getUser_num() != user_num) {
            request.setAttribute("alertMsg", "문의 내역을 찾을 수 없거나 접근 권한이 없습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/com/inquiry/inquiryList.do");
            return "common/alert.jsp";
        }

        if (inquiry.getStatus() == 2) {
            request.setAttribute("alertMsg", "답변 완료된 문의는 삭제할 수 없습니다.");
            request.setAttribute("redirectUrl", request.getContextPath()
                    + "/com/inquiry/inquiryDetail.do?inquiry_num=" + inquiry_num);
            return "common/alert.jsp";
        }

        dao.softDeleteInquiry(inquiry_num, user_num);

        request.setAttribute("alertMsg", "문의가 삭제되었습니다.");
        request.setAttribute("redirectUrl", request.getContextPath() + "/com/inquiry/inquiryList.do");

        return "common/alert.jsp";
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