package kr.match.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.users.dao.UsersDAO;

public class MatchRecordUpdateAction implements Action {
	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		Long user_num = (Long)session.getAttribute("user_num");
		
		if(user_num == null) {
	    	 return "redirect:"+request.getContextPath()+"/users/loginForm.do";
	    }
	     
	    UsersDAO userDAO = UsersDAO.getInstance();
	    int myRole = userDAO.getMyRole(user_num);
	     
	    if(myRole != 3) {
	    	 request.setAttribute("notice_msg", "접근 권한이 없습니다.");
	    	 request.setAttribute("notice_url", request.getContextPath()+"/match/list.do");
	    	 return "common/alert_view.jsp";
	    }
	    
	    long match_num = Long.parseLong(request.getParameter("match_num"));
	    int home_score = Integer.parseInt(request.getParameter("home_score"));
	    int away_score = Integer.parseInt(request.getParameter("away_score"));
	    
	    MatchDAO matchDAO = MatchDAO.getInstance();
	    matchDAO.updateMatchResult(match_num, home_score, away_score, user_num);
	    
		return "redirect:/com/match/detail.do?match_num=" + match_num;
	}

}
