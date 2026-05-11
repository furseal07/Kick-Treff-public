package kr.community.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.community.dao.CommunityDAO;
import kr.community.vo.CommunityVO;
import kr.controller.Action;
import kr.util.PagingUtil;

public class CommunityListAction implements Action{

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		// TODO Auto-generated method stub
		String pageNum = request.getParameter("pageNum");
		//검색
		String keyfield = request.getParameter("keyfield");
		String keyword = request.getParameter("keyword");
		String category = request.getParameter("category");
		if(category == null) category = "all";
		
		if(keyfield == null) keyfield = "title";
		if(keyword == null) keyword = "";
		
		if(pageNum == null) pageNum = "1";
		
		CommunityDAO dao = CommunityDAO.getInstance();
		int count = dao.getBoardCount(keyfield, keyword,category);

		PagingUtil page = new PagingUtil(
		    Integer.parseInt(pageNum),
		    count,
		    10,
		    10,
		    "/com/community/list.do"
		);

		List<CommunityVO> list = null;
		if(count > 0) {
		    list = dao.getBoardList(
		        page.getStartRow(),
		        page.getEndRow(),
		        keyfield,
		        keyword,
		        category
		    );
		}
		request.setAttribute("postList", list);
		request.setAttribute("totalCount", count);
		request.setAttribute("pagingHtml", page.getPage());
		
		return "community/list.jsp";
	}
    
}
