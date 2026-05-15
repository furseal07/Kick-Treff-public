package kr.cs.action;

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
		Long user_num = (Long)session.getAttribute("user_num");
		
		if(user_num == null) {
			return "redirect:/users/loginUserForm.do";
		}  
		
		Long inquiry_num = Long.parseLong(request.getParameter("inquiry_num"));
		
		InquiryDAO dao = InquiryDAO.getInstance();
		InquiryVO inquiry = dao.getInquiry(inquiry_num);
		
		if(inquiry.getUser_num() == user_num) {
			dao.deleteInquiry(inquiry_num);
		}
		
		return "redirect:/com/inquiry/inquiryList.do";
		
		
	}

}
