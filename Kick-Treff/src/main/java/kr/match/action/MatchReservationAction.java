package kr.match.action;

import java.sql.Date;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.stadiums.dao.StadiumsDAO;
import kr.stadiums.vo.StadiumsVO;

public class MatchReservationAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		//유저 번호 확인
		//클럽 팀장 확인
		
		HttpSession session = request.getSession();
		Long stadium_num = Long.parseLong(request.getParameter("stadium_num"));
		StadiumsDAO stadiumsDAO = StadiumsDAO.getInstance();
		StadiumsVO stadium = stadiumsDAO.getStadium(stadium_num);
		
		//Date res_date = Date.valueOf(request.getParameter("res_date"));
		
		request.setAttribute("stadium", stadium);
		
		return "match/matchReservationForm.jsp";
	}

}
