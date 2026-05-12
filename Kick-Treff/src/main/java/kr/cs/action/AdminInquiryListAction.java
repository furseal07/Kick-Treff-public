package kr.cs.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.cs.dao.InquiryDAO;
import kr.cs.vo.InquiryVO;

public class AdminInquiryListAction implements Action{

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		 InquiryDAO dao = InquiryDAO.getInstance();
	        List<InquiryVO> list = dao.getAdminInquiryList();
	        int pendingCount = dao.getPendingCount();
	        int completedCount = dao.getCompletedCount();
	        request.setAttribute("list", list); 
			request.setAttribute("pendingCount", pendingCount);
			request.setAttribute("completedCount", completedCount);
	        return "inquiry/adminInquiryList.jsp";
	}

}
