package kr.match.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.match.vo.MatchesVO;
import kr.team.dao.ClubDAO;
import kr.team.vo.ClubMembersVO;
import kr.users.dao.UsersDAO;
import kr.users.vo.UsersVO;

public class InsertMatchAction implements Action{

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		Long user_num = 
				(Long)session.getAttribute("user_num");
		if(user_num==null) {//로그인이 되지 않은 경우
			return "redirect:/users/loginUserForm.do";
		}
		ClubDAO clubDAO = ClubDAO.getInstance();
		ClubMembersVO clubmem = clubDAO.getMyClubNum(user_num);
		Long club_num = clubmem.getClub_num();
		Integer role = clubmem.getRole();
		if(club_num == null || role != 1) {	//클럽 팀장인지 확인
			return "redirect:/com/match/list.do";
		}
		
		
		//폼에서 값받기
		long stadium_num = Long.parseLong(request.getParameter("stadium_num"));
		String res_date = request.getParameter("res_date");
		String res_time = request.getParameter("res_time");
		
		String match_title = request.getParameter("match_title");
		int pnum = Integer.parseInt(request.getParameter("pnum"));
		int tier = Integer.parseInt(request.getParameter("tier"));
		
		MatchesVO match = new MatchesVO();
		match.setUser_num(user_num);
		match.setHome_num(club_num); //클럽 번호
		match.setMatch_title(match_title);
		match.setPnum(pnum);
		match.setTier(tier);
		
		MatchDAO dao = MatchDAO.getInstance();
		dao.insertReservationAndMatch(stadium_num, user_num, res_date, res_time, match);
		
		
		return "redirect:/com/match/list.do";
	}

}
