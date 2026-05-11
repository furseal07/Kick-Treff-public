package kr.inquiry.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.cs.dao.InquiryDAO;
import kr.cs.vo.InquiryVO;

public class InquiryWriteAction implements Action{

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		HttpSession session = request.getSession();
		Integer user_num = (Integer)session.getAttribute("user_num");
		if(user_num == null) {
			return "redirect:/auth/loginForm.do";
		}
		
		InquiryVO inquiry = new InquiryVO();
		inquiry.setUser_num(user_num);
		inquiry.setTitle(request.getParameter("title"));
		inquiry.setContent(request.getParameter("content"));
		
		InquiryDAO dao = InquiryDAO.getInstance();
		dao.insertInquiry(inquiry);
		
		return "redirect:/cs/inquiryList.do";
	}

}
