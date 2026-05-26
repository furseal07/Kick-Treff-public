package kr.match.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.match.vo.MatchListVO;
import kr.users.dao.UsersDAO;

public class RefMatchListAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
	    Long user_num = (Long) session.getAttribute("user_num");
	     
	    if(user_num == null) {
			request.setAttribute("notice_msg", "로그인 후 이용 가능합니다.");
        	request.setAttribute("notice_url", request.getContextPath()+"/users/loginUserForm.do");
        	return "common/alert_view.jsp";
		}
	     
	    UsersDAO userDAO = UsersDAO.getInstance();
	    int myRole = userDAO.getMyRole(user_num);
	     
	    if(myRole != 3) {
	    	 request.setAttribute("notice_msg", "접근 권한이 없습니다.");
	    	 request.setAttribute("notice_url", request.getContextPath()+"/match/list.do");
	    	 return "common/alert_view.jsp";
	    }
	    String recordFilter = request.getParameter("recordFilter");
	    MatchDAO dao = MatchDAO.getInstance();
	     
	    List<MatchListVO> list = dao.getRefMatchList(user_num, recordFilter);
	     
	    request.setAttribute("list", list);
	    request.setAttribute("recordFilter", recordFilter);
	    request.setAttribute("activeSide", "ref-matches");
	     
		return "ref/refMatchList.jsp";
	}

}
