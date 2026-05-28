package kr.match.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.match.vo.MatchDetailVO;
import kr.team.dao.ClubDAO;
import kr.team.vo.ClubMembersVO;

public class InsertMatchApplicationsAction implements Action {
	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
	    HttpSession session = request.getSession(false);

	    Long user_num = null;

	    if (session != null) {
	        user_num = (Long) session.getAttribute("user_num");
	    }

	    if (user_num == null) {
	        request.setAttribute("notice_msg", "로그인 후 매치 신청이 가능합니다.");
	        request.setAttribute("notice_url", request.getContextPath() + "/users/loginUserForm.do");
	        return "common/alert_view.jsp";
	    }

	    String matchNumParam = request.getParameter("match_num");

	    if (matchNumParam == null || matchNumParam.trim().length() == 0) {
	        request.setAttribute("notice_msg", "잘못된 접근입니다.");
	        request.setAttribute("notice_url", request.getContextPath() + "/com/match/list.do");
	        return "common/alert_view.jsp";
	    }

	    long match_num = Long.parseLong(matchNumParam);

	    ClubDAO clubDAO = ClubDAO.getInstance();
	    ClubMembersVO clubmem = clubDAO.getMyClubNum(user_num);

	    if (clubmem == null || clubmem.getClub_num() <= 0) {
	        request.setAttribute("notice_msg", "클럽에 소속된 팀장만 매치 신청이 가능합니다.");
	        request.setAttribute("notice_url", request.getContextPath() + "/com/match/list.do");
	        return "common/alert_view.jsp";
	    }

	    long club_num = clubmem.getClub_num();
	    int role = clubmem.getRole();

	    if (role != 2) {
	        request.setAttribute("notice_msg", "팀장만 매치 신청이 가능합니다.");
	        request.setAttribute("notice_url", request.getContextPath() + "/com/match/detail.do?match_num=" + match_num);
	        return "common/alert_view.jsp";
	    }

	    MatchDAO dao = MatchDAO.getInstance();
	    MatchDetailVO detail = dao.getMatchDetail(match_num);

	    if (detail == null) {
	        request.setAttribute("notice_msg", "존재하지 않는 경기입니다.");
	        request.setAttribute("notice_url", request.getContextPath() + "/com/match/list.do");
	        return "common/alert_view.jsp";
	    }

	    if (detail.getStatus() != 1) {
	        request.setAttribute("notice_msg", "모집중인 경기만 신청할 수 있습니다.");
	        request.setAttribute("notice_url", request.getContextPath() + "/com/match/detail.do?match_num=" + match_num);
	        return "common/alert_view.jsp";
	    }

	    if (detail.getAway_num() > 0) {
	        request.setAttribute("notice_msg", "이미 상대팀이 확정된 경기입니다.");
	        request.setAttribute("notice_url", request.getContextPath() + "/com/match/detail.do?match_num=" + match_num);
	        return "common/alert_view.jsp";
	    }

	    if (detail.getHome_num() == club_num) {
	        request.setAttribute("notice_msg", "본인 팀이 개설한 경기는 신청할 수 없습니다.");
	        request.setAttribute("notice_url", request.getContextPath() + "/com/match/detail.do?match_num=" + match_num);
	        return "common/alert_view.jsp";
	    }

	    if (dao.hasMatchApplication(match_num, club_num)) {
	        request.setAttribute("notice_msg", "이미 신청한 경기입니다.");
	        request.setAttribute("notice_url", request.getContextPath() + "/com/match/detail.do?match_num=" + match_num);
	        return "common/alert_view.jsp";
	    }

	    dao.insertMatchApplication(match_num, club_num);

	    return "redirect:/com/match/detail.do?match_num=" + match_num;
	}

}
