package kr.match.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.match.vo.MatchDetailVO;
import kr.team.dao.ClubDAO;
import kr.team.vo.ClubMembersVO;

public class InsertMatchApplicationsAction implements Action {
	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
        Long user_num = (Long) session.getAttribute("user_num");
        
        long match_num = Long.parseLong(request.getParameter("match_num"));

        ClubDAO clubDAO = ClubDAO.getInstance();
        ClubMembersVO clubmem = clubDAO.getMyClubNum(user_num);
        
        long club_num = clubmem.getClub_num();
        int role = clubmem.getRole();
        
        MatchDAO dao = MatchDAO.getInstance();
        MatchDetailVO detail = dao.getMatchDetail(match_num);
        
        dao.insertMatchApplication(match_num, club_num);
        

        return "redirect:/com/match/detail.do?match_num=" + match_num;
	}

}
