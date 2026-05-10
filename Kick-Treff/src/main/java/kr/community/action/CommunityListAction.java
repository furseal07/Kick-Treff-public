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
		if(pageNum == null) pageNum = "1";
		
		CommunityDAO dao = CommunityDAO.getInstance();
		int count = dao.getBoardCount();
		PagingUtil page = new PagingUtil(Integer.parseInt(pageNum), count,10,10,
				"/com/community/list.do");
		List<CommunityVO> list = null;
		if(count >0) {
			list = dao.getBoardList(page.getStartRow(), page.getEndRow());
			
		}
		request.setAttribute("postList", list);
		request.setAttribute("totalCount", count);
		request.setAttribute("pagingHtml", page.getPage());
		
		return "community/list.jsp";
	}
    
}
