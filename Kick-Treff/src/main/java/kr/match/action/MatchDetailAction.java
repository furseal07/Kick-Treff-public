package kr.match.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.match.vo.MatchAttendanceVO;
import kr.match.vo.MatchDetailVO;
import kr.team.dao.ClubDAO;
import kr.team.vo.ClubMembersVO;

public class MatchDetailAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		Long user_num = (Long)session.getAttribute("user_num");
		long match_num = Long.parseLong(request.getParameter("match_num"));
		
		boolean hasApplied = false;
		Integer role = null;
        Long club_num = null;
        
        if (user_num != null) {
            ClubDAO clubDAO = ClubDAO.getInstance();
            ClubMembersVO member = clubDAO.getMyClubNum(user_num);
            
            if (member != null) {
                role = member.getRole();
                club_num = member.getClub_num();
                MatchDAO dao = MatchDAO.getInstance();
                hasApplied = dao.hasMatchApplication(match_num, club_num);
            }
        }
		
        
		
		MatchDAO dao = MatchDAO.getInstance();
		MatchDetailVO detail = dao.getMatchDetail(match_num);
		
		Long home_num = detail.getHome_num();
		Long away_num = detail.getAway_num();
		
		List<MatchAttendanceVO> homeList = dao.getAttendanceList(match_num, home_num);
		List<MatchAttendanceVO> awayList = dao.getAttendanceList(match_num, away_num);
		
		request.setAttribute("hasApplied", hasApplied);
		request.setAttribute("club_num", club_num);
		request.setAttribute("role", role);
		request.setAttribute("detail", detail);
		request.setAttribute("homeList", homeList);
		request.setAttribute("awayList", awayList);
		return "match/matchDetail.jsp";
	}

}
