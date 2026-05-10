package kr.community.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.community.dao.CommunityDAO;
import kr.community.vo.CommunityVO;
import kr.controller.Action;

public class CommunityWriteAction implements Action{
	

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		long user_num = (Long) session.getAttribute("user_num");
		
		CommunityVO board = new CommunityVO();
		board.setUser_num(user_num);
		board.setCategory(Integer.parseInt(request.getParameter("category")));
		board.setTitle(request.getParameter("title"));
		board.setContent(request.getParameter("content"));
		
		CommunityDAO dao = CommunityDAO.getInstance();
		dao.insertBoard(board);
		
		return "redirect:/com/community/list.do";
	}
}
