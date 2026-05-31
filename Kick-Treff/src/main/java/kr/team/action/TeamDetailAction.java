package kr.team.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.team.dao.ClubDAO;
import kr.team.vo.ClubVO;
import kr.util.AuthUtil;
import kr.team.dao.ClubJoinRequestDAO;

/**
 * 클럽 상세 화면 Action
 * URL: /com/team/detail.do?club_num=클럽번호
 *
 * 비로그인도 조회 가능.
 * 가입 신청/팀 관리 버튼 노출 여부는 로그인 및 소속팀 여부로 판단한다.
 */
public class TeamDetailAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
        request.setCharacterEncoding("UTF-8");

        int clubNum = parseInt(request.getParameter("club_num"), 0);

        if (clubNum <= 0) {
            request.setAttribute("alertMsg", "잘못된 클럽 정보입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/com/team/list.do");
            return "common/alert.jsp";
        }

        ClubDAO dao = ClubDAO.getInstance();
        ClubVO club = dao.getClub(clubNum);

        if (club == null) {
            request.setAttribute("alertMsg", "존재하지 않거나 해체된 클럽입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/com/team/list.do");
            return "common/alert.jsp";
        }

        ClubVO myClub = null;
        
        if (AuthUtil.isLogin(request)) {
            int userNum = AuthUtil.getLoginUserNum(request);

            if (userNum > 0) {
                myClub = dao.getMyClub(userNum);
            }
        }

        int joinRequestStatus = 0;

        if (AuthUtil.isLogin(request)) {
            int userNum = AuthUtil.getLoginUserNum(request);

            if (userNum > 0) {
                ClubJoinRequestDAO joinDao = ClubJoinRequestDAO.getInstance();
                joinRequestStatus = joinDao.getJoinRequestStatus(userNum, clubNum);
            }
        }

        
        
        
        boolean loggedIn = AuthUtil.isLogin(request);
        boolean isMyClub = false;
        boolean canJoin = false;
        boolean isLeader = false;

        if (loggedIn) {
            int userNum = AuthUtil.getLoginUserNum(request);

            if (userNum > 0) {
                myClub = dao.getMyClub(userNum);

                if (myClub != null) {
                    request.getSession().setAttribute("myClubNum", myClub.getClubNum());
                    isMyClub = myClub.getClubNum() == club.getClubNum();
                    isLeader = dao.isClubLeader(club.getClubNum(), userNum);
                } else {
                    request.getSession().removeAttribute("myClubNum");
                }

             // status 1 = 모집중, 무소속 로그인 사용자, 정원 미달일 때만 가입 신청 가능
                boolean clubHasRoom = club.getMemberCount() < club.getMaxNumber();

                canJoin = myClub == null && club.getStatus() == 1 && clubHasRoom;
            }
        }

        request.setAttribute("club", club);
        request.setAttribute("myClub", myClub);
        request.setAttribute("loggedIn", loggedIn);
        request.setAttribute("isMyClub", isMyClub);
        request.setAttribute("isLeader", isLeader);
        request.setAttribute("canJoin", canJoin);
        request.setAttribute("joinRequestStatus", joinRequestStatus);

        return "team/teamDetail.jsp";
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
