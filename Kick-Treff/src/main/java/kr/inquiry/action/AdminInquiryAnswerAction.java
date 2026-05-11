package kr.inquiry.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.cs.dao.InquiryDAO;

public class AdminInquiryAnswerAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

      /*  request.setCharacterEncoding("UTF-8");

        int inquiry_num = Integer.parseInt(request.getParameter("inquiry_num"));
        String answer = request.getParameter("answer");

        InquiryDAO dao = InquiryDAO.getInstance();
        dao.updateInquiryAnswer(inquiry_num, answer);*/

    	return "cs/adminInquiryAnswerForm.jsp";
    }
}