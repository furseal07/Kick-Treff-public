package kr.match.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.match.dao.MatchDAO;

public class MatchDeleteAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		MatchDAO dao = MatchDAO.getInstance();
		long match_num = Long.parseLong(request.getParameter("match_num"));
		dao.deleteMatch(match_num);
		
		return "redirect:/com/match/list.do";
	}

}
