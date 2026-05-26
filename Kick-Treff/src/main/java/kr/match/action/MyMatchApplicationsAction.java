package kr.match.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.match.vo.MatchApplicationVO;
import kr.team.dao.ClubDAO;
import kr.team.vo.ClubMembersVO;

public class MyMatchApplicationsAction implements Action{

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
        Long user_num = (Long) session.getAttribute("user_num");
        if(user_num == null) {
        	request.setAttribute("notice_msg", "로그인 후 이용 가능합니다.");
        	request.setAttribute("notice_url", "redirect:/users/loginUserForm.do");
        	return "common/alert_view.jsp";
        }
        
        ClubDAO clubDAO = ClubDAO.getInstance();
        ClubMembersVO clubmem = clubDAO.getMyClubNum(user_num);
        
        long club_num = clubmem.getClub_num();
        
        int role = clubmem.getRole();
        MatchDAO matchDAO = MatchDAO.getInstance();
        List<MatchApplicationVO> list = matchDAO.getMyMatchApplications(club_num);
        
        request.setAttribute("role", role);
        request.setAttribute("list", list);
        request.setAttribute("activeSide", "my-match-applications");
        
		return "match/myMatchApplications.jsp";
	}

}
