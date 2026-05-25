package kr.cs.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.cs.dao.InquiryDAO;
import kr.cs.vo.InquiryVO;
import kr.util.AuthUtil;

public class InquiryWriteAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

        int user_num = AuthUtil.getLoginUserNum(request);

        if (user_num <= 0) {
            return AuthUtil.loginRequired(request);
        }

        int inquiry_type = parseInt(request.getParameter("inquiry_type"), 4);
        String title = nvl(request.getParameter("title"));
        String content = nvl(request.getParameter("content"));

        if (title.length() == 0) {
            request.setAttribute("alertMsg", "문의 제목을 입력해주세요.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/com/inquiry/inquiryWriteForm.do");
            return "common/alert.jsp";
        }

        if (title.length() > 100) {
            request.setAttribute("alertMsg", "문의 제목은 100자 이내로 입력해주세요.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/com/inquiry/inquiryWriteForm.do");
            return "common/alert.jsp";
        }

        if (content.length() == 0) {
            request.setAttribute("alertMsg", "문의 내용을 입력해주세요.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/com/inquiry/inquiryWriteForm.do");
            return "common/alert.jsp";
        }

        if (content.length() > 3000) {
            request.setAttribute("alertMsg", "문의 내용은 3000자 이내로 입력해주세요.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/com/inquiry/inquiryWriteForm.do");
            return "common/alert.jsp";
        }

        InquiryVO inquiry = new InquiryVO();
        inquiry.setUser_num(user_num);
        inquiry.setInquiry_type(inquiry_type);
        inquiry.setTitle(title);
        inquiry.setContent(content);

        InquiryDAO dao = InquiryDAO.getInstance();
        dao.insertInquiry(inquiry);

        request.setAttribute("alertMsg", "문의가 접수되었습니다.");
        request.setAttribute("redirectUrl", request.getContextPath() + "/com/inquiry/inquiryList.do");

        return "common/alert.jsp";
    }

    private String nvl(String value) {
        return value == null ? "" : value.trim();
    }

    private int parseInt(String value, int defaultValue) {
        try {
            if (value == null || value.trim().length() == 0) {
                return defaultValue;
            }

            return Integer.parseInt(value.trim());

        } catch (Exception e) {
            return defaultValue;
        }
    }
}