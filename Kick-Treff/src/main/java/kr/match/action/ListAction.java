package kr.match.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.match.vo.MatchListVO;
import kr.team.vo.ClubMembersVO;
import kr.util.PagingUtil;

public class ListAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		
		String pageNum = request.getParameter("pageNum");
		if(pageNum == null) pageNum="1";
		
		String sType = request.getParameter("sType");
		String status = request.getParameter("status");
		String region = request.getParameter("region");
		String resDate = request.getParameter("resDate");
		String tier = request.getParameter("tier");
		
		MatchDAO dao = MatchDAO.getInstance();
		dao.updateExpiredMatchStatus();
		int count = dao.getMatchCount(sType,status, region, resDate, tier);
		
		String addKey = "";
		if (sType != null && !"".equals(sType)) addKey += "&sType=" + sType;
		if (status != null && !"".equals(status)) addKey += "&status=" + status;
		if (region != null && !"".equals(region)) addKey += "&region=" + region;
		if (resDate != null && !"".equals(resDate)) addKey += "&resDate=" + resDate;
		if (tier != null && !"".equals(tier)) addKey += "&tier=" + tier;
		
		PagingUtil page = new PagingUtil(Integer.parseInt(pageNum),count,20,10,"list.do",addKey);
		
				
		List<MatchListVO> list = null;
		if(count > 0 ) {
			list = dao.getListMatch(page.getStartRow(), page.getEndRow(), sType,status, region, resDate, tier);
		}
		
		request.setAttribute("count", count);
		request.setAttribute("list", list);
		request.setAttribute("page", page.getPage());
		return "match/list.jsp";
	}

}
