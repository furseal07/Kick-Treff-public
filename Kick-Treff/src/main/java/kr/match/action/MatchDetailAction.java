package kr.match.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.match.vo.MatchAttendanceVO;
import kr.match.vo.MatchDetailVO;

public class MatchDetailAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		long match_num = Long.parseLong(request.getParameter("match_num"));
		
		MatchDAO dao = MatchDAO.getInstance();
		
		MatchDetailVO detail = dao.getMatchDetail(match_num);
		Long home_num = Long.parseLong(request.getParameter("home_num"));
		Long away_num = Long.parseLong(request.getParameter("away_num"));
		List<MatchAttendanceVO> homeList = dao.getAttendanceList(match_num, home_num);
		List<MatchAttendanceVO> awayList = dao.getAttendanceList(match_num, away_num);
		
		request.setAttribute("detail", detail);
		request.setAttribute("homeList", homeList);
		request.setAttribute("awayList", awayList);
		return null;
	}

}
