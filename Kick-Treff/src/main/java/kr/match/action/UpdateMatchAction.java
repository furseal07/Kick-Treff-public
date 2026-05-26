package kr.match.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.match.vo.MatchesVO;
import kr.team.dao.ClubDAO;
import kr.team.vo.ClubMembersVO;

public class UpdateMatchAction implements Action {
	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		Long user_num = 
				(Long)session.getAttribute("user_num");
		if(user_num == null) {
			request.setAttribute("notice_msg", "로그인 후 이용 가능합니다.");
        	request.setAttribute("notice_url", request.getContextPath()+"/users/loginUserForm.do");
        	return "common/alert_view.jsp";
		}
		ClubDAO clubDAO = ClubDAO.getInstance();
		ClubMembersVO clubmem = clubDAO.getMyClubNum(user_num);
		Long club_num = clubmem.getClub_num();
		Integer role = clubmem.getRole();
		if(club_num == null || role != 2) {	//클럽 팀장인지 확인
			return "redirect:/com/match/list.do";
		}
		
		long match_num = Long.parseLong(request.getParameter("match_num"));
		long stadium_num = Long.parseLong(request.getParameter("stadium_num"));
		String res_date = request.getParameter("res_date");
		String res_time = request.getParameter("res_time");
		
		String match_title = request.getParameter("match_title");
		int pnum = Integer.parseInt(request.getParameter("pnum"));
		int tier = Integer.parseInt(request.getParameter("tier"));
		
		MatchesVO match = new MatchesVO();
		match.setMatch_num(match_num);
		match.setUser_num(user_num);
		match.setHome_num(club_num); //클럽 번호
		match.setMatch_title(match_title);
		match.setPnum(pnum);
		match.setTier(tier);
		
		MatchDAO dao = MatchDAO.getInstance();
		dao.updateMatch(match, stadium_num, res_date, res_time);
		return "redirect:/com/match/list.do";
	}

}
