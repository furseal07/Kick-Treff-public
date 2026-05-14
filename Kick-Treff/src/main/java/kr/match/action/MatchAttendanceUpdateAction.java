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

public class MatchAttendanceUpdateAction implements Action{
	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		long user_num = (Long)session.getAttribute("user_num");
		long match_num = Long.parseLong(request.getParameter("match_num"));
		int status = Integer.parseInt(request.getParameter("status"));
		
		ClubDAO clubDAO = ClubDAO.getInstance();
		ClubMembersVO cmember = clubDAO.getMyClubNum(user_num);
		long club_num = cmember.getClub_num();
		
		MatchDAO matchDAO = MatchDAO.getInstance();
		Map<String,Object> mapAjax = new HashMap<String,Object>();
		if(status == 2) {
			boolean full = matchDAO.isMatchFUll(match_num, club_num);
			
			if(full) {
				mapAjax.put("result","full");
				mapAjax.put("message","참가 인원이 꽉 차서 신청 할 수 없습니다");
				return StringUtil.parseJSON(request, mapAjax);
			}
		}
		
		
		matchDAO.updateAttendanceStatus(match_num, user_num, status);
		
		mapAjax.put("result","success");
		mapAjax.put("status", status);
		
		return StringUtil.parseJSON(request, mapAjax);
	}

}
