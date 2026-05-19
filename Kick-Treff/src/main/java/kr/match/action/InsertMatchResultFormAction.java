package kr.match.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.match.vo.MatchDetailVO;
import kr.users.dao.UsersDAO;

public class InsertMatchResultFormAction implements Action {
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
	    
	    MatchDAO matchDAO = MatchDAO.getInstance();
	    MatchDetailVO detail = matchDAO.getMatchDetail(match_num);
	    
	    request.setAttribute("detail", detail);
	    request.setAttribute("activeSide", "ref-pending");
	    
		return "ref/matchRecordForm.jsp";
	}

}
