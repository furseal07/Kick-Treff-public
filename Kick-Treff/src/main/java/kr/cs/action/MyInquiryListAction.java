package kr.cs.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.cs.dao.InquiryDAO;
import kr.cs.vo.InquiryVO;
import kr.util.PagingUtil;

public class MyInquiryListAction implements Action{

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();

		Long user_num = (Long)session.getAttribute("user_num");

		if(user_num == null) {
		    return "redirect:/users/loginUserForm.do";
		}

		String pageNum = request.getParameter("pageNum");
		if(pageNum==null) pageNum = "1";
		int currentPage = Integer.parseInt(pageNum);
		
		//검색 조건
		String status = request.getParameter("status");
		String searchType = request.getParameter("searchType");
		String keyword = request.getParameter("keyword");
		
		// status는 1=답변 대기, 2=답변 완료만 허용
		if (!"1".equals(status) && !"2".equals(status)) {
		    status = "";
		}

		InquiryDAO dao = InquiryDAO.getInstance();
		
		// 현재 탭/검색 조건에 맞는 목록 개수
		int count = dao.getMyInquiryCount(user_num,status,searchType,keyword);
		
		// 상단 요약 카드용 전체 개수
		int totalCount = dao.getMyInquiryCount(user_num, "", null, null);
		int pendingCount = dao.getMyInquiryStatusCount(user_num, 1);
		int completedCount = dao.getMyInquiryStatusCount(user_num, 2);
		
		PagingUtil page = new PagingUtil(
				currentPage, //현재 페이지
				count,       //전체 게시글 수
				10,          //한 페이지당 게시글 수
				10,          //페이지 번호 개수
				request.getContextPath() + "/com/inquiry/inquiryList.do"
			);
		
		List<InquiryVO> list = null;

		if(count > 0) {
			list = dao.getMyInquiryList(
				user_num,
				page.getStartRow(),
				page.getEndRow(),
				status,
				searchType,
				keyword
			);
		}
		
		request.setAttribute("count", count);
		request.setAttribute("totalCount", totalCount);
		request.setAttribute("list", list);

		if(count > 0) {
			request.setAttribute("pagingHtml", page.getPage());
		} else {
			request.setAttribute("pagingHtml", "");
		}
		request.setAttribute("status", status);
		request.setAttribute("searchType", searchType);
		request.setAttribute("keyword", keyword);
		request.setAttribute("pendingCount", pendingCount);
		request.setAttribute("completedCount", completedCount);
		return "inquiry/myInquiryList.jsp";
	}

}
