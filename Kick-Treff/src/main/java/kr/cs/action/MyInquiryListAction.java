package kr.cs.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.cs.dao.InquiryDAO;
import kr.cs.vo.InquiryVO;

public class MyInquiryListAction implements Action{

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		Integer user_num = (Integer)session.getAttribute("user_num");
		
		if(user_num == null) {
			return "redirect:/auth/loginForm.do";
		}
		
		InquiryDAO dao =InquiryDAO.getInstance();
		List<InquiryVO> list = dao.getMyInquiry(user_num);
		
		request.setAttribute("list", list);
		
		return "/WEB-INF/views/cs/myInquiryList.jsp";
	}

}
