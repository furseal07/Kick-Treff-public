package kr.cs.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.cs.dao.InquiryDAO;
import kr.cs.vo.InquiryVO;
import kr.users.vo.UsersVO;
import kr.util.AuthUtil;
import kr.util.PagingUtil;

public class AdminInquiryListAction implements Action{

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		
		  // 인증 체크 추가
        HttpSession session = request.getSession(false);
        UsersVO loginUser = null;

        if (session != null && session.getAttribute("loginUser") instanceof UsersVO) {
            loginUser = (UsersVO) session.getAttribute("loginUser");
        }

        if (loginUser == null) {
            return AuthUtil.loginRequired(request);
        }

        if (loginUser.getRole() != 9) {
            request.setAttribute("alertMsg", "관리자만 접근할 수 있습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/main/main.do");
            return "common/alert.jsp";
        }
		
		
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
