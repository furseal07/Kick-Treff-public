package kr.match.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.match.vo.MatchDetailVO;
import kr.match.vo.MatchesVO;

public class MatchUpdateAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		Long user_num = (Long)session.getAttribute("user_num");
		
		if(user_num == null) {
			return "";
		}
		long match_num = Long.parseLong(request.getParameter("match_num"));
		
		//개설자 체크
		
		MatchDAO dao = MatchDAO.getInstance();
		MatchDetailVO detail = dao.getMatchDetail(match_num);
		
		//모집 중 확인 status == 1
		if(detail.getStatus() != 1) {
			request.setAttribute("error", "수정할 수 없는 상태입니다.");
			return "";
		}
		
		long   stadium_num  = Long.parseLong(request.getParameter("stadium_num"));
        String res_date     = request.getParameter("res_date");
        String res_time     = request.getParameter("res_time");

        MatchesVO match = new MatchesVO();
        match.setMatch_num(match_num);
        match.setMatch_title(request.getParameter("match_title"));
        match.setPnum(Integer.parseInt(request.getParameter("pnum")));
        match.setTier(Integer.parseInt(request.getParameter("tier")));
        dao.updateMatch(match, stadium_num, res_date, res_time);
        
        
		return ""+match_num;
	}

}
