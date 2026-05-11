package kr.inquiry.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.cs.dao.InquiryDAO;
import kr.cs.vo.InquiryVO;

public class MyInquiryDeleteAction implements Action{

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		HttpSession session = request.getSession();
		Integer user_num = (Integer)session.getAttribute("user_num");
		
		if(user_num == null) {
			return "redirect:/auth/loginForm.do";
		}
		
		int inquiry_num = Integer.parseInt(request.getParameter("inquiry_num"));
		
		InquiryDAO dao = InquiryDAO.getInstance();
		InquiryVO inquiry = dao.getInquiry(inquiry_num);
		
		if(inquiry.getUser_num() == user_num) {
			dao.deleteInquiry(inquiry_num);
		}
		
		return "redirect:/cs/myInquiryList.do";
		
		
	}

}
