package kr.match.action;

import java.util.HashMap;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.team.dao.ClubDAO;
import kr.team.vo.ClubMembersVO;
import kr.util.StringUtil;

public class CancelMatchApplicationAction implements Action{
	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		Map<String,Object> mapAjax = new HashMap<>();
		
		HttpSession session = request.getSession();
		Long user_num = (Long)session.getAttribute("user_num");
		
		long apply_num = Long.parseLong(request.getParameter("apply_num"));
		
		ClubDAO clubDAO = ClubDAO.getInstance();
		ClubMembersVO clubmem = clubDAO.getMyClubNum(user_num);
		
		long club_num = clubmem.getClub_num();
		
		MatchDAO matchDAO = MatchDAO.getInstance();
		matchDAO.cancelMatchApplication(apply_num, club_num);
		mapAjax.put("result", "success");
		
		return StringUtil.parseJSON(request, mapAjax);
	}

}
