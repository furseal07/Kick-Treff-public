package kr.cs.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.cs.dao.InquiryDAO;
import kr.cs.vo.InquiryVO;
import kr.util.PagingUtil;

public class AdminInquiryListAction implements Action{

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		String status = request.getParameter("status");
		String sort = request.getParameter("sort");
		
		String pageNum = request.getParameter("pageNum");
		String pageUrl = request.getContextPath() + "/adm/inquiryList.do";
		if(pageNum == null) pageNum = "1";
		int currentPage = Integer.parseInt(pageNum);
		
		String searchType = request.getParameter("searchType");
		String keyword = request.getParameter("keyword");
		
		InquiryDAO dao = InquiryDAO.getInstance();
		int count = dao.getInquiryCount(status,searchType,keyword);
		
		String addKey = "&status=" + (status == null ? "" : status)
	              + "&sort=" + (sort == null ? "" : sort);
	        

	PagingUtil page = new PagingUtil(
	    searchType,
	    keyword,
	    currentPage,
	    count,
	    10,
	    10,
	   pageUrl,
	    addKey
	);
	
	
	
	        List<InquiryVO> list = null;
	        if(count > 0) {
	        	list = dao.getAdminInquiryList(page.getStartRow(), page.getEndRow(), status, sort,searchType,keyword);
	        }
	        int pendingCount = dao.getPendingCount();
	        int completedCount = dao.getCompletedCount();
	        
	        request.setAttribute("count", count);
	        request.setAttribute("list", list); 
	        request.setAttribute("pagingHtml", page.getPage());
			request.setAttribute("pendingCount", pendingCount);
			request.setAttribute("completedCount", completedCount);
	        return "inquiry/adminInquiryList.jsp";
	}

}
