package kr.cs.action;

import java.io.PrintWriter;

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
		Long user_num = (Long)session.getAttribute("user_num");
		if(user_num == null) {
			return "redirect:/users/loginUserForm.do";
		}
		
		InquiryVO inquiry = new InquiryVO();
		inquiry.setUser_num(user_num.intValue());
		inquiry.setTitle(request.getParameter("title"));
		inquiry.setContent(request.getParameter("content"));
		
		InquiryDAO dao = InquiryDAO.getInstance();
		dao.insertInquiry(inquiry);
	
		response.setContentType("text/html; charset=UTF-8");

		PrintWriter out = response.getWriter();

		out.println("<script>");
		out.println("alert('문의작성이 완료되었습니다.');");
		out.println("location.href='" + request.getContextPath() + "/com/inquiry/inquiryList.do';");
		out.println("</script>");

		out.close();

		return null;
	}

}
