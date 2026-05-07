package kr.dashboard.action;

import java.util.ArrayList;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.dashboard.dao.DashBoardDAO;
import kr.dashboard.vo.DashBoardVO;
import kr.util.AuthUtil;

public class DashBoardAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }
        // 로그인 기능 연결 전 테스트용 사용자 번호
        /*int userNum = 1001;

        DashBoardDAO dao = DashBoardDAO.getInstance();
        DashBoardVO dashboard = dao.getDashboard(userNum);

        // 아직 다른 도메인 데이터는 미구현이므로 null 방지
        if (dashboard.getMatches() == null) {
            dashboard.setMatches(new ArrayList<DashBoardVO.MatchItemVO>());
        }

        if (dashboard.getChats() == null) {
            dashboard.setChats(new ArrayList<DashBoardVO.ChatItemVO>());
        }

        if (dashboard.getMyPosts() == null) {
            dashboard.setMyPosts(new ArrayList<DashBoardVO.MyPostVO>());
        }

        if (dashboard.getRecentAlarms() == null) {
            dashboard.setRecentAlarms(new ArrayList<DashBoardVO.AlarmVO>());
        }

        dashboard.setPlayedCount(0);
        dashboard.setWinCount(0);
        dashboard.setDrawCount(0);
        dashboard.setLoseCount(0);
        dashboard.setWinRate(0);
        dashboard.setGoalCount(0);
        dashboard.setAssistCount(0);
        dashboard.setMomCount(0);
        dashboard.setTierProgressNote("경기 데이터 연결 전입니다.");

        request.setAttribute("dashboard", dashboard);*/

        return "user/dashboard.jsp";
    }
}