package kr.team.action;

import java.net.URLEncoder;
import java.util.List;
import java.util.Map;
import java.util.Set;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.team.dao.ClubDAO;
import kr.team.dao.ClubJoinRequestDAO;
import kr.team.vo.ClubSearchVO;
import kr.team.vo.ClubVO;
import kr.util.AuthUtil;

public class TeamListAction implements Action {

    private static final int PAGE_SIZE = 9;
    private static final int PAGE_BLOCK = 5;

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

        ClubSearchVO search = new ClubSearchVO();
        search.setStatus(trim(request.getParameter("status")));
        search.setSido(trim(request.getParameter("sido")));
        search.setSigungu(trim(request.getParameter("sigungu")));
        search.setTier(trim(request.getParameter("tier")));
        search.setSort(trim(request.getParameter("sort")));
        search.setKeyword(trim(request.getParameter("keyword")));

        if (search.getSort().length() == 0) {
            search.setSort("recent");
        }

        int currentPage = parseInt(request.getParameter("page"), 1);

        if (currentPage < 1) {
            currentPage = 1;
        }

        ClubDAO dao = ClubDAO.getInstance();

        int totalCount = dao.getClubCount(search);
        int totalPages = totalCount == 0 ? 1 : (int)Math.ceil(totalCount / (double)PAGE_SIZE);

        if (currentPage > totalPages) {
            currentPage = totalPages;
        }

        int startRow = (currentPage - 1) * PAGE_SIZE + 1;
        int endRow = currentPage * PAGE_SIZE;

        List<ClubVO> teamList = dao.getClubList(search, startRow, endRow);

        int startPage = ((currentPage - 1) / PAGE_BLOCK) * PAGE_BLOCK + 1;
        int endPage = startPage + PAGE_BLOCK - 1;

        if (endPage > totalPages) {
            endPage = totalPages;
        }

        ClubVO myClub = null;
        Map<String, Integer> myClubStat = null;
        int myClubMemberCount = 0;
        int loginUserNum = 0;

        if (AuthUtil.isLogin(request)) {
            loginUserNum = AuthUtil.getLoginUserNum(request);

            if (loginUserNum > 0) {
                myClub = dao.getMyClub(loginUserNum);

                if (myClub != null) {
                    myClubMemberCount = dao.getClubMemberCount(myClub.getClubNum());
                    myClubStat = dao.getClubStat(myClub.getClubNum());
                    request.getSession().setAttribute("myClubNum", myClub.getClubNum());
                } else {
                    request.getSession().removeAttribute("myClubNum");
                }
            }
        }
        
        if (loginUserNum > 0) {
            Set<Integer> pendingClubNumSet =
                    ClubJoinRequestDAO.getInstance().getMyPendingClubNumSet(loginUserNum);

            for (ClubVO club : teamList) {
                club.setPendingJoinRequest(
                        pendingClubNumSet.contains(Integer.valueOf(club.getClubNum()))
                );
            }
        }

        request.setAttribute("teamList", teamList);
        request.setAttribute("totalCount", totalCount);
        request.setAttribute("currentPage", currentPage);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("startPage", startPage);
        request.setAttribute("endPage", endPage);
        request.setAttribute("filterQuery", buildFilterQuery(search));

        request.setAttribute("myClub", myClub);
        request.setAttribute("myClubStat", myClubStat);
        request.setAttribute("myClubMemberCount", myClubMemberCount);

        request.setAttribute("recruitingCount", dao.getClubStatusCount(1));
        request.setAttribute("closedCount", dao.getClubStatusCount(2));
        request.setAttribute("sigunguList", dao.getSigunguList(search.getSido()));

        return "team/teamList.jsp";
    }

    private String buildFilterQuery(ClubSearchVO search) throws Exception {
        StringBuilder sb = new StringBuilder();

        appendParam(sb, "status", search.getStatus());
        appendParam(sb, "sido", search.getSido());
        appendParam(sb, "sigungu", search.getSigungu());
        appendParam(sb, "tier", search.getTier());
        appendParam(sb, "sort", search.getSort());
        appendParam(sb, "keyword", search.getKeyword());

        return sb.toString();
    }

    private void appendParam(StringBuilder sb, String key, String value) throws Exception {
        if (value == null || value.trim().length() == 0) {
            return;
        }

        if (sb.length() > 0) {
            sb.append("&");
        }

        sb.append(URLEncoder.encode(key, "UTF-8"));
        sb.append("=");
        sb.append(URLEncoder.encode(value, "UTF-8"));
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }

    private int parseInt(String value, int defaultValue) {
        try {
            if (value == null || value.trim().length() == 0) {
                return defaultValue;
            }

            return Integer.parseInt(value.trim());
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }
}