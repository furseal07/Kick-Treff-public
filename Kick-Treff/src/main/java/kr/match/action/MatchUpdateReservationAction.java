package kr.match.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.match.vo.MatchDetailVO;
import kr.stadiums.dao.StadiumsDAO;
import kr.stadiums.vo.StadiumsVO;

public class MatchUpdateReservationAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		long match_num = Long.parseLong(request.getParameter("match_num"));
		Long stadium_num = Long.parseLong(request.getParameter("stadium_num"));
		StadiumsDAO stadiumsDAO = StadiumsDAO.getInstance();
		StadiumsVO stadium = stadiumsDAO.getStadium(stadium_num);
		
		MatchDAO matchDAO = MatchDAO.getInstance();
		MatchDetailVO match = matchDAO.getMatchDetail(match_num);
		
		request.setAttribute("match", match);
		request.setAttribute("stadium", stadium);
		return "match/matchUpdateReservation.jsp";
	}

}
