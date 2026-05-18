package kr.users.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.team.dao.ClubDAO;
import kr.users.dao.UsersDAO;

public class LoginUserFormAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		UsersDAO dao = UsersDAO.getInstance();
        ClubDAO dao2 = ClubDAO.getInstance();
        MatchDAO dao3 = MatchDAO.getInstance(); 
        
        //유저수, 클럽수 가져오기
        request.setAttribute("totalClubCount", dao2.getClubStatusCount(1));
        
        request.setAttribute("totalUserCount", dao.getTotalPlayer() );
        
        request.setAttribute("totalGameCount", dao3.getMonthlyMatch());
		
		return "users/loginForm.jsp";
	}

}

