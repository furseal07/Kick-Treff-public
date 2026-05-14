package kr.match.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.match.vo.MatchApplicationVO;
import kr.team.dao.ClubDAO;
import kr.team.vo.ClubMembersVO;

public class ReceivedMatchApplicationAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		long user_num = (Long)session.getAttribute("user_num");
		
		ClubDAO clubDAO = ClubDAO.getInstance();
		ClubMembersVO clubmem = clubDAO.getMyClubNum(user_num);
		long club_num = clubmem.getClub_num();
		
		MatchDAO matchDAO = MatchDAO.getInstance();
		List<MatchApplicationVO> list = matchDAO.getMatchApplications(club_num);
		
		request.setAttribute("list", list);
		request.setAttribute("activeSide", "match-applications");
		
		return "match/receivedMatchApplications.jsp";
	}

}
