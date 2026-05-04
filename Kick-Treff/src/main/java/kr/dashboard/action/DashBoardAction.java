package kr.dashboard.action;

import java.util.ArrayList;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.dashboard.vo.DashBoardVO;

/**
 * 사용자 대시보드 깡통 화면 Action
 * DB 연결 없이 화면 레이아웃만 먼저 확인한다.
 */
public class DashBoardAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        DashBoardVO dashboard = new DashBoardVO();

        // 상단 사용자 요약 깡통 데이터
        dashboard.setNickname("KICKER");
        dashboard.setTierLabel("UNRANKED");
        dashboard.setPrimaryPosition("미설정");
        dashboard.setMyClub(null);

        // 나의 기록 0 처리
        dashboard.setPlayedCount(0);
        dashboard.setWinCount(0);
        dashboard.setDrawCount(0);
        dashboard.setLoseCount(0);
        dashboard.setWinRate(0);
        dashboard.setGoalCount(0);
        dashboard.setAssistCount(0);
        dashboard.setMomCount(0);

        // 하단 정보 0 처리
        dashboard.setMannerScore(0);
        dashboard.setPointBalance(0);
        dashboard.setTierProgressNote("경기 데이터 연결 전입니다.");

        // 목록형 데이터는 빈 리스트로 처리
        dashboard.setMatches(new ArrayList<DashBoardVO.MatchItemVO>());
        dashboard.setMyPosts(new ArrayList<DashBoardVO.MyPostVO>());
        dashboard.setChats(new ArrayList<DashBoardVO.ChatItemVO>());
        dashboard.setRecentAlarms(new ArrayList<DashBoardVO.AlarmVO>());

        request.setAttribute("dashboard", dashboard);

        return "user/dashboard.jsp";
    }
}