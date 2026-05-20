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
import kr.match.dao.MatchDAO;
import kr.match.vo.MatchListVO;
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
    	List<Map<String, Object>> lastMatchList = new ArrayList<>();

    	Map<String, Object> m1 = new HashMap<>();
    	m1.put("matchNum",     501);
    	m1.put("homeClubName", "마포 FC");
    	m1.put("homeLogo",     "🔵");
    	m1.put("awayClubName", "강남 UTD");
    	m1.put("awayLogo",     "🟢");
    	m1.put("homeScore",    3);
    	m1.put("awayScore",    1);
    	m1.put("dateLabel",    "05.18 (일) 14:00");
    	m1.put("venueLabel",   "월드컵경기장");
    	lastMatchList.add(m1);

    	Map<String, Object> m2 = new HashMap<>();
    	m2.put("matchNum",     502);
    	m2.put("homeClubName", "서초 레알");
    	m2.put("homeLogo",     "🔴");
    	m2.put("awayClubName", "노원 시티");
    	m2.put("awayLogo",     "🟡");
    	m2.put("homeScore",    2);
    	m2.put("awayScore",    2);
    	m2.put("dateLabel",    "05.17 (토) 11:00");
    	m2.put("venueLabel",   "서초종합운동장");
    	lastMatchList.add(m2);

    	Map<String, Object> m3 = new HashMap<>();
    	m3.put("matchNum",     503);
    	m3.put("homeClubName", "은평 유나이티드");
    	m3.put("homeLogo",     "🟣");
    	m3.put("awayClubName", "송파 아틀레티");
    	m3.put("awayLogo",     "⚪");
    	m3.put("homeScore",    0);
    	m3.put("awayScore",    1);
    	m3.put("dateLabel",    "05.17 (토) 16:00");
    	m3.put("venueLabel",   "은평풋살파크");
    	lastMatchList.add(m3);

    	Map<String, Object> m4 = new HashMap<>();
    	m4.put("matchNum",     504);
    	m4.put("homeClubName", "도봉 스파르타");
    	m4.put("homeLogo",     "🟠");
    	m4.put("awayClubName", "중랑 드래곤즈");
    	m4.put("awayLogo",     "🟤");
    	m4.put("homeScore",    4);
    	m4.put("awayScore",    2);
    	m4.put("dateLabel",    "05.16 (금) 19:00");
    	m4.put("venueLabel",   "도봉체육관");
    	lastMatchList.add(m4);

    	Map<String, Object> m5 = new HashMap<>();
    	m5.put("matchNum",     505);
    	m5.put("homeClubName", "관악 FC");
    	m5.put("homeLogo",     "🔶");
    	m5.put("awayClubName", "동작 바르셀");
    	m5.put("awayLogo",     "🔷");
    	m5.put("homeScore",    1);
    	m5.put("awayScore",    3);
    	m5.put("dateLabel",    "05.15 (목) 18:00");
    	m5.put("venueLabel",   "관악풋살경기장");
    	lastMatchList.add(m5);

    	request.setAttribute("lastMatchList", lastMatchList);
    	// 기존 heroLastMatch 단일 객체는 제거 또는 첫 번째 항목으로 대체
    	request.setAttribute("heroLastMatch", m1);
        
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
    // 선택된 날짜 파라미터
       String selectedDate = request.getParameter("date");

       // 값 없으면 오늘
       if (selectedDate == null || selectedDate.isEmpty())
       {
           selectedDate = today.format(formatter);
       }

       // 탭 생성
       List<String> dateTabs = new ArrayList<>();

       for (int r = 0; r < 7; r++)
       {
           dateTabs.add(today.plusDays(r).format(formatter));
       }

       request.setAttribute("dateTabs", dateTabs);

       // 선택 날짜
       request.setAttribute("activeDate", selectedDate);
       
       //일당 매치 가져오기
       MatchDAO dao1 = MatchDAO.getInstance();
       List<MatchListVO> matchList = dao1.getDailyMatches(selectedDate);

       // 시간대별로 그룹핑된 매치
       Map<String, List<MatchListVO>> scheduleByTime =
    	        new LinkedHashMap<>();

       for(MatchListVO vo : matchList)
       {
           String time = vo.getRes_time();

           // 해당 시간대 리스트 없으면 생성
           if(!scheduleByTime.containsKey(time))
           {
               scheduleByTime.put(time, new ArrayList<>());
           }

           // 시간대에 경기 추가
           scheduleByTime.get(time).add(vo);
       }

       request.setAttribute("scheduleByTime", scheduleByTime);

       
       //티커 정보
       
   	request.setAttribute("MOM", "알로하");
       
        return "main/main.jsp";
    }
}