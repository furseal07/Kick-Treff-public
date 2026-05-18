package kr.match.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.match.vo.MatchListVO;

public class MyMatchListAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		long user_num = (Long)session.getAttribute("user_num");
		
		String matchStatus = request.getParameter("matchStatus");
		
		MatchDAO matchDAO = MatchDAO.getInstance();
		List<MatchListVO> list = matchDAO.getMyMatchList(user_num, matchStatus);
		
		request.setAttribute("list", list);
		request.setAttribute("matchStatus", matchStatus);
		request.setAttribute("activeSide", "my-match-list");
		
		return "match/myMatchList.jsp";
	}

}
