package kr.dashboard.action;

import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.dashboard.dao.DashBoardDAO;
import kr.dashboard.vo.DashBoardVO;
import kr.dashboard.vo.DashBoardVO.ChatItemVO;
import kr.dashboard.vo.DashBoardVO.MatchItemVO;

/**
 * 사용자 대시보드 액션 (깡통)
 *
 * URL:  /usr/dashboard.do
 * View: /WEB-INF/views/usr/dashboard.jsp
 *
 * 데이터 소스:
 *  - 회원/클럽/게시글/알림 → DB (DashBoardDAO)
 *  - 매치/채팅/통계 → 더미 (다른 팀원 도메인 또는 추후 구현)
 *
 * TODO: 로그인 세션에서 user_num 추출. 지금은 1로 하드코딩.
 */
public class DashBoardAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        // TODO: 로그인 세션 체크
        // HttpSession session = request.getSession();
        // Integer userNum = (Integer) session.getAttribute("user_num");
        // if (userNum == null) return "redirect:/member/loginForm.do";

        // 깡통 단계: 하드코딩
        int userNum = 1;

        // 1. DAO로 DB 데이터 가져오기
        DashBoardDAO dao = DashBoardDAO.getInstance();
        DashBoardVO dashboard = dao.getDashboard(userNum);

        // 2. 더미 데이터 채우기 (DB 안 쓰는 영역)
        fillDummyMatches(dashboard);
        fillDummyChats(dashboard);
        fillDummyStats(dashboard);

        request.setAttribute("dashboard", dashboard);
        return "user/dashboard.jsp";
    }


    /** 매치 일정/결과 (더미) - 추후 매치 도메인 DAO로 교체 */
    private void fillDummyMatches(DashBoardVO d) {
        List<MatchItemVO> ms = new ArrayList<>();
        ms.add(match(101, daysFromNow(7),  "목", "19:00",
                "KICK-TREFF FC vs 드림팀", "월드컵경기장 제2구장",
                "UPCOMING", null));
        ms.add(match(102, daysFromNow(-7), "토", "20:00",
                "KICK-TREFF FC 3:2 FC 서울", "잠실종합운동장",
                "WIN", "3:2"));
        ms.add(match(103, daysFromNow(-14),"토", "18:00",
                "블루윙즈 1:1 KICK-TREFF FC", "강남실내풋살장",
                "DRAW", "1:1"));
        d.setMatches(ms);
    }

    /** 채팅/알림 (더미) - 추후 채팅 도메인 DAO로 교체 */
    private void fillDummyChats(DashBoardVO d) {
        List<ChatItemVO> cs = new ArrayList<>();
        cs.add(chat(301, "강민재", "내일 경기 시간 변경 가능한가요?", "방금 전",   2, false));
        cs.add(chat(302, "이정훈", "포지션 협의했던 거 OK입니다",     "5분 전",   1, false));
        cs.add(chat(303, null,     "한강FC가 대전을 신청했어요",       "1시간 전", 0, true));
        cs.add(chat(304, null,     "MOM에 선정되셨어요!",             "어제",     0, true));
        d.setChats(cs);
    }

    /** 통계 (더미) - 추후 매치 결과 집계로 교체 */
    private void fillDummyStats(DashBoardVO d) {
        d.setPlayedCount(12);
        d.setWinCount(8);
        d.setDrawCount(2);
        d.setLoseCount(2);
        d.setWinRate(66);
        d.setGoalCount(8);
        d.setAssistCount(5);
        d.setMomCount(3);
        d.setTierProgressNote("배치 경기 5/5 완료 · 다음 목표: Gold 승격 (36pt 필요)");
    }


    // ── 헬퍼 ──
    private static MatchItemVO match(int n, Date date, String wd, String time,
                                     String teams, String venue, String status, String score) {
        MatchItemVO m = new MatchItemVO();
        m.setMatchNum(n); m.setMatchDate(date); m.setWeekday(wd); m.setTimeLabel(time);
        m.setTeamsLine(teams); m.setVenue(venue); m.setStatus(status); m.setScoreLabel(score);
        return m;
    }
    private static ChatItemVO chat(int n, String partner, String preview, String time, int unread, boolean isAlarm) {
        ChatItemVO c = new ChatItemVO();
        c.setChatroomNum(n); c.setPartnerName(partner); c.setPreview(preview);
        c.setTimeLabel(time); c.setUnreadCount(unread); c.setAlarm(isAlarm);
        return c;
    }
    private static Date daysFromNow(int days) {
        Calendar cal = Calendar.getInstance();
        cal.add(Calendar.DAY_OF_MONTH, days);
        return cal.getTime();
    }
}