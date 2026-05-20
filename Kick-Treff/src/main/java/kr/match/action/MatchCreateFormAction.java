package kr.match.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.stadiums.dao.StadiumsDAO;
import kr.stadiums.vo.StadiumsVO;
import kr.team.dao.ClubDAO;
import kr.team.vo.ClubMembersVO;
import kr.util.PagingUtil;

public class MatchCreateFormAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		Long user_num = (Long)session.getAttribute("user_num");
		if(user_num == null) {
			request.setAttribute("notice_msg", "로그인 후 이용 가능합니다.");
			request.setAttribute("notice_url", request.getContextPath()+"/users/loginUserForm.do");
			return "common/alert_view.jsp";
		}
		
		ClubDAO clubDAO = ClubDAO.getInstance();
		ClubMembersVO member = clubDAO.getMyClubNum(user_num);
		
		if(member == null) {
			request.setAttribute("notice_msg", "클럽 생성 후 이용 가능합니다.");
			request.setAttribute("notice_url", request.getContextPath()+"/user/team/createForm.do");
			return "common/alert_view.jsp";
		}
		
		int role = member.getRole();
		if(role != 2) {
			request.setAttribute("notice_msg", "팀장만 매치 개설 가능합니다.");
			request.setAttribute("notice_url", request.getContextPath()+"/com/match/list.do");
			return "common/alert_view.jsp";
		}
		
		String pageNum = request.getParameter("pageNum");
		if(pageNum == null) pageNum = "1";
		
		String region = request.getParameter("region");
		
		StadiumsDAO stadiumsDAO = StadiumsDAO.getInstance();
		int count = stadiumsDAO.getStadiumCount(region);
		
		String addKey = "";
		if (region != null && !"".equals(region)) addKey += "&region=" +region;
		
		PagingUtil page = new PagingUtil(Integer.parseInt(pageNum),count,5,10,"matchCreateForm.do",addKey);
		List<StadiumsVO> list = null;
		if(count >0) {
			list = stadiumsDAO.getListStadiums(page.getStartRow(), page.getEndRow(), region);
		}
		
		request.setAttribute("count", count);
		request.setAttribute("list", list);
		request.setAttribute("page", page.getPage());
		
		
		return "match/matchCreateForm.jsp";
	}

}
