package kr.main.action;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.record.dao.RecordDAO;
import kr.record.vo.RecordVO;
import kr.team.dao.ClubDAO;
import kr.users.dao.UsersDAO;

/**
 * 메인 페이지 (랜딩)
 *
 * URL:  /com/main.do
 * View: /WEB-INF/views/com/main.jsp
 *
 * 깡통 단계:
 *   - 모든 데이터 더미 (Map / List<Map>)
 *   - 다양한 도메인 데이터를 한 번에 모아서 보여줌
 *   - VO/DAO 없음
 *
 * 섹션:
 *   1. HERO        — 큰 제목 + 지난 매치 결과 + 통계 카운터
 *   2. RANKING     — TOP 10 (개인/팀, 골/어시/MOM 탭)
 *   3. SCHEDULE    — 날짜별 경기 일정
 *
 * TODO (통합 후):
 *   - 매치 도메인 DAO 호출 (지난 매치, 경기 일정)
 *   - 회원 도메인 DAO 호출 (랭킹, 플레이어 수)
 *   - 클럽 도메인 DAO 호출 (등록 팀 수)
 */
public class MainAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        // ═══════════════════════════════════════════════
        // 1. HERO — 지난 매치 결과
        // ═══════════════════════════════════════════════
        Map<String, Object> heroLastMatch = new HashMap<>();
        heroLastMatch.put("matchNum",     500);
        heroLastMatch.put("homeClubName", "마포 FC");
        heroLastMatch.put("homeLogo",     "🔵");
        heroLastMatch.put("awayClubName", "강남 UTD");
        heroLastMatch.put("awayLogo",     "🟢");
        heroLastMatch.put("homeScore",    3);
        heroLastMatch.put("awayScore",    1);
        heroLastMatch.put("dateLabel",    "06.02 (월) 14:00");
        heroLastMatch.put("venueLabel",   "월드컵경기장");
        request.setAttribute("heroLastMatch", heroLastMatch);
        
        UsersDAO dao = UsersDAO.getInstance();
        ClubDAO dao2 = ClubDAO.getInstance();
        
        // 통계 카운터
        
        //나중에 수정 필요
        request.setAttribute("totalClubCount", dao2.getClubStatusCount(1));
        
        request.setAttribute("totalUserCount", dao.getTotalPlayer() );
        //골, 어시
        String option = request.getParameter("option");
        
        String option2 = request.getParameter("moption");

        // ═══════════════════════════════════════════════
        // 2. RANKING — TOP 10 (개인 - 골 기준)
        // ═══════════════════════════════════════════════
      
        if (option == null) {
            option = "goal";
        }
        
        if (option2 == null) {
            option2 = "individual";
        }
        
        if (option.equals("goal"))
        {
        	if(option2.equals("team"))
        	{
        		List<RecordVO> GoalTOPteam = new ArrayList<>();
        		GoalTOPteam = RecordDAO.getInstance().getGoalsTopByTeam();
        		request.setAttribute("rankingGoal", GoalTOPteam);
        	}
        	else
        	{
        	List<RecordVO> GoalTOP = new ArrayList<>();
        	GoalTOP = RecordDAO.getInstance().getGoalsTop();
        	request.setAttribute("rankingGoal", GoalTOP);
        	}
        }
        else if(option.equals("assist"))
        {
        	if(option2.equals("team"))
        	{
        		List<RecordVO> AssistTOPteam = new ArrayList<>();
        		AssistTOPteam = RecordDAO.getInstance().getAssitsTopByTeam();
        		request.setAttribute("rankingAssist", AssistTOPteam);
        	}
        	else
        	{
        	List<RecordVO> AssistTOP = new ArrayList<>();
        	AssistTOP = RecordDAO.getInstance().getAssistTop();
        	request.setAttribute("rankingAssist", AssistTOP);
        	}
        }
        else
        {
        	if(option2.equals("team"))
        	{
        		List<RecordVO> MomTOPteam = new ArrayList<>();
            	MomTOPteam = RecordDAO.getInstance().getMOMTopteam();
            	request.setAttribute("rankingMom", MomTOPteam);
        	}
        	else
        	{
        	List<RecordVO> MomTOP = new ArrayList<>();
        	MomTOP = RecordDAO.getInstance().getMOMTop();
        	request.setAttribute("rankingMom", MomTOP);
        	}
        }
        
        // ═══════════════════════════════════════════════
        // 3. SCHEDULE — 날짜별 경기 일정
        // ═══════════════════════════════════════════════
        // 날짜 탭 (오늘 기준 1주일)
       LocalDate today = LocalDate.now();
       DateTimeFormatter formatter = DateTimeFormatter.ofPattern("M/d");
       
       List<String> dateTabs = new ArrayList<>();
       
       for (int r = 0; r < 7; r++)
       {
    	   dateTabs.add(today.plusDays(r).format(formatter));
       }
       
       request.setAttribute("dateTabs", dateTabs);
       
       request.setAttribute("activeDate", today.format(formatter));

        // 시간대별로 그룹핑된 매치
        Map<String, List<Map<String, Object>>> scheduleByTime = new LinkedHashMap<>();

        List<Map<String, Object>> time17 = new ArrayList<>();
        time17.add(scheduleMatch(601, "LV.1", "서울 FC",   "🔵", "강남 UTD",  "🟢", "3:1", "done"));
        time17.add(scheduleMatch(602, "LV.2", "번개풋살", "⚡", "독수리FC", "🦅", "2:0", "done"));
        scheduleByTime.put("17:00", time17);

        List<Map<String, Object>> time15 = new ArrayList<>();
        time15.add(scheduleMatch(603, "LV.1", "마포킥킥", "🟠", "한강 FC",   "🔴", "1:1", "done"));
        time15.add(scheduleMatch(604, "LV.3", "레드스타", "⭐", "강남 UTD",  "🟢", "1:3", "done"));
        scheduleByTime.put("15:00", time15);

        List<Map<String, Object>> time14 = new ArrayList<>();
        time14.add(scheduleMatch(605, "LV.1", "번개풋살", "⚡", "서울 FC",   "🔵", "0:2", "done"));
        time14.add(scheduleMatch(606, "LV.2", "마포킥킥", "🟠", "독수리FC", "🦅", "3:1", "done"));
        scheduleByTime.put("14:00", time14);

        request.setAttribute("scheduleByTime", scheduleByTime);

        return "main/main.jsp";
    }


    // ═══ 헬퍼 ═══
    private static Map<String, Object> player(int rank, String nickname, String clubName, int score) {
        Map<String, Object> m = new HashMap<>();
        m.put("rank",     rank);
        m.put("nickname", nickname);
        m.put("clubName", clubName);
        m.put("score",    score);
        return m;
    }

    private static Map<String, Object> scheduleMatch(int matchNum, String level,
                                                     String homeClub, String homeLogo,
                                                     String awayClub, String awayLogo,
                                                     String score, String status) {
        Map<String, Object> m = new HashMap<>();
        m.put("matchNum", matchNum);
        m.put("level",    level);
        m.put("homeClub", homeClub);
        m.put("homeLogo", homeLogo);
        m.put("awayClub", awayClub);
        m.put("awayLogo", awayLogo);
        m.put("score",    score);
        m.put("status",   status);  // done/upcoming/live
        return m;
    }
}