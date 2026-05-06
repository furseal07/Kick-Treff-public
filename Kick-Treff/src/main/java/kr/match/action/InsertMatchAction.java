package kr.match.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.match.vo.MatchesVO;
import kr.users.dao.UsersDAO;
import kr.users.vo.UsersVO;

public class InsertMatchAction implements Action{

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		Long user_num = 
				(Long)session.getAttribute("user_num");
		if(user_num==null) {//로그인이 되지 않은 경우
			return "redirect:/member/loginForm.do";
		}
		//
		//UsersDAO dao = UsersDAO.getInstance();
		//UsersVO user = dao.
		if(true) {	//클럽 팀장인지 확인
			
		}
		
		//폼에서 값받기
		long stadium_num = Long.parseLong(request.getParameter("stadium_num"));
		String res_date = request.getParameter("res_date");
		String res_time = request.getParameter("res_date");
		
		String match_title = request.getParameter("match_title");
		int pnum = Integer.parseInt(request.getParameter("pnum"));
		int tier = Integer.parseInt(request.getParameter("tier"));
		
		MatchesVO match = new MatchesVO();
		match.setUser_num(user_num);
		match.setHome_num(user_num); //클럽 번호
		match.setMatch_title(match_title);
		match.setPnum(pnum);
		match.setTier(tier);
		
		MatchDAO dao = MatchDAO.getInstance();
		dao.insertReservationAndMatch(stadium_num, user_num, res_date, res_time, match);
		
		
		return "redirect:/match/list.do";
	}

}
