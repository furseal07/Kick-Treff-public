package kr.match.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.match.vo.MatchListVO;

public class MyMatchListAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		Long user_num = (Long)session.getAttribute("user_num");
		
		if(user_num == null) {
			request.setAttribute("notice_msg", "로그인 후 이용 가능합니다.");
        	request.setAttribute("notice_url", request.getContextPath()+"/users/loginUserForm.do");
        	return "common/alert_view.jsp";
		}
		
		String matchStatus = request.getParameter("matchStatus");
		
		MatchDAO matchDAO = MatchDAO.getInstance();
		matchDAO.updateExpiredMatchStatus();
		
		List<MatchListVO> list = matchDAO.getMyMatchList(user_num, matchStatus);
		
		request.setAttribute("list", list);
		request.setAttribute("matchStatus", matchStatus);
		request.setAttribute("activeSide", "my-matches");
		
		return "match/myMatchList.jsp";
	}

}
