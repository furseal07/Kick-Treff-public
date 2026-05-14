package kr.match.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.match.vo.MatchListVO;
import kr.team.dao.ClubDAO;
import kr.team.vo.ClubMembersVO;

public class ClubMatchListAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		long user_num = (Long)session.getAttribute("user_num");
		
		ClubDAO clubDAO = ClubDAO.getInstance();
		ClubMembersVO clubmem = clubDAO.getMyClubNum(user_num);
		
		long club_num = clubmem.getClub_num();
		
		MatchDAO dao = MatchDAO.getInstance();
		List<MatchListVO> list = dao.getClubMatchList(club_num, user_num);
		
		if(list != null) {
			for (MatchListVO vo : list) {
				int attendanceCount = dao.getAttendanceCount(vo.getMatch_num(), club_num);
				vo.setAttendance_count(attendanceCount);
			}
		}
		
		request.setAttribute("list", list);
		request.setAttribute("activeSide", "match-list");
		
		return "match/clubMatchList.jsp";
	}

}
