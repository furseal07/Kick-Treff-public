package kr.team.action;

import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.team.dao.ClubDAO;
import kr.team.dao.ClubJoinRequestDAO;
import kr.team.vo.ClubVO;
import kr.util.AuthUtil;

/**
 * 사용자 대시보드 내부용 클럽 상세 Action.
 *
 * URL:
 *   /user/team/detail.do?club_num=...
 *
 * 특징:
 *   - 로그인 필수
 *   - club_num이 없으면 로그인 사용자의 소속 클럽으로 이동
 *   - 사용자 사이드바가 유지되는 user/team/detail.jsp로 forward
 */
public class UserTeamDetailAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int userNum = AuthUtil.getLoginUserNum(request);

        if (userNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        ClubDAO dao = ClubDAO.getInstance();
        ClubVO myClub = dao.getMyClub(userNum);

        int clubNum = parseInt(request.getParameter("club_num"), 0);

        if (clubNum <= 0 && myClub != null) {
            clubNum = myClub.getClubNum();
        }

        if (clubNum <= 0) {
            request.setAttribute("alertMsg", "소속된 클럽이 없습니다. 클럽 찾기에서 팀을 찾아보세요.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/team/list.do");
            return "common/alert.jsp";
        }

        ClubVO club = dao.getClub(clubNum);

        if (club == null) {
            request.setAttribute("alertMsg", "존재하지 않는 클럽입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/team/list.do");
            return "common/alert.jsp";
        }
        
        int joinRequestStatus = 0;
        
        ClubJoinRequestDAO joinDao = ClubJoinRequestDAO.getInstance();
        joinRequestStatus = joinDao.getJoinRequestStatus(userNum, clubNum);
        boolean isBanned = joinDao.isBanned(userNum, clubNum);

        boolean myClubFlag = false;
        boolean captainFlag = false;
        boolean canApply = false;

        if (myClub != null && myClub.getClubNum() == club.getClubNum()) {
            myClubFlag = true;
        }

        if (club.getUserNum() == userNum) {
            captainFlag = true;
        }

        if (myClub == null && club.getStatus() == 1) {
            canApply = true;
        }
        
        if (myClub == null && club.getStatus() == 1 && !isBanned) {
            canApply = true;
        }
        
        if (myClub != null) {
            request.getSession().setAttribute("myClubNum", myClub.getClubNum());
        } else {
            request.getSession().removeAttribute("myClubNum");
        }

        Map<String, Integer> clubStat = dao.getClubStat(club.getClubNum());
        int memberCount = dao.getClubMemberCount(club.getClubNum());

        request.setAttribute("club", club);
        request.setAttribute("clubStat", clubStat);
        request.setAttribute("memberCount", memberCount);
        request.setAttribute("myClub", myClub);
        request.setAttribute("isMyClub", Boolean.valueOf(myClubFlag));
        request.setAttribute("isCaptain", Boolean.valueOf(captainFlag));
        request.setAttribute("canApply", Boolean.valueOf(canApply));
        request.setAttribute("joinRequestStatus", joinRequestStatus);
        request.setAttribute("isBanned", Boolean.valueOf(isBanned));

        return "user/team/detail.jsp";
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
