package kr.match.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.match.vo.MatchListVO;
import kr.team.dao.ClubDAO;
import kr.team.vo.ClubMembersVO;
import kr.util.PagingUtil;

public class ListAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

	    String pageNum = request.getParameter("pageNum");
	    if (pageNum == null) pageNum = "1";

	    String sType = request.getParameter("sType");
	    String status = request.getParameter("status");
	    String region = request.getParameter("region");
	    String resDate = request.getParameter("resDate");
	    String tier = request.getParameter("tier");

	    /*
	     * 현재 로그인 사용자의 클럽/팀장 여부 조회
	     * 목록에서 신청하기 버튼 노출 조건에 사용한다.
	     */
	    HttpSession session = request.getSession(false);

	    Long user_num = null;
	    long myClubNum = 0;
	    int clubRole = 0;
	    boolean isClubLeader = false;

	    if (session != null) {
	        user_num = (Long) session.getAttribute("user_num");
	    }

	    if (user_num != null) {
	        ClubDAO clubDAO = ClubDAO.getInstance();
	        ClubMembersVO myClub = clubDAO.getMyClubNum(user_num);

	        if (myClub != null && myClub.getClub_num() > 0) {
	            myClubNum = myClub.getClub_num();
	            clubRole = myClub.getRole();
	            isClubLeader = clubRole == 2;

	            session.setAttribute("myClubNum", myClubNum);
	            session.setAttribute("clubRole", clubRole);
	            session.setAttribute("isClubLeader", Boolean.valueOf(isClubLeader));
	        } else {
	            session.removeAttribute("myClubNum");
	            session.removeAttribute("clubRole");
	            session.removeAttribute("isClubLeader");
	        }
	    }

	    MatchDAO dao = MatchDAO.getInstance();
	    dao.updateExpiredMatchStatus();

	    int count = dao.getMatchCount(sType, status, region, resDate, tier);

	    String addKey = "";

	    if (sType != null && !"".equals(sType)) addKey += "&sType=" + sType;
	    if (status != null && !"".equals(status)) addKey += "&status=" + status;
	    if (region != null && !"".equals(region)) addKey += "&region=" + region;
	    if (resDate != null && !"".equals(resDate)) addKey += "&resDate=" + resDate;
	    if (tier != null && !"".equals(tier)) addKey += "&tier=" + tier;

	    PagingUtil page = new PagingUtil(
	        Integer.parseInt(pageNum),
	        count,
	        20,
	        10,
	        "list.do",
	        addKey
	    );

	    List<MatchListVO> list = null;

	    if (count > 0) {
	        list = dao.getListMatch(
	            page.getStartRow(),
	            page.getEndRow(),
	            sType,
	            status,
	            region,
	            resDate,
	            tier,
	            myClubNum
	        );
	    }

	    request.setAttribute("count", count);
	    request.setAttribute("list", list);
	    request.setAttribute("page", page.getPage());

	    request.setAttribute("myClubNum", myClubNum);
	    request.setAttribute("clubRole", clubRole);
	    request.setAttribute("isClubLeader", Boolean.valueOf(isClubLeader));

	    return "match/list.jsp";
	}

}
