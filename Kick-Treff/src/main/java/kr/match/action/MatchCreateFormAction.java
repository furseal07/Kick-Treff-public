package kr.match.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.stadiums.dao.StadiumsDAO;
import kr.stadiums.vo.StadiumsVO;
import kr.team.dao.ClubDAO;
import kr.util.PagingUtil;

public class MatchCreateFormAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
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
