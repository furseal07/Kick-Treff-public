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
    	
    	List<MatchListVO> list = RecordDAO.getInstance().getLatestMatches();

    	List<Map<String, Object>> lastMatchList = new ArrayList<>();

    	for (MatchListVO match : list) {
    	    Map<String, Object> m = new HashMap<>();
    	    m.put("matchNum",     match.getMatch_num());
    	    m.put("homeClubName", match.getHome_name());
    	    m.put("homeLogo",     match.getHome_photo());
    	    m.put("awayClubName", match.getAway_name());
    	    m.put("awayLogo",     match.getAway_photo());
    	    m.put("homeScore",    match.getHome_score());
    	    m.put("awayScore",    match.getAway_score());
    	    m.put("dateLabel",    match.getRes_date() + " " + match.getRes_time());
    	    m.put("venueLabel",   match.getStadiumName());
    	    lastMatchList.add(m);
    	}

    	request.setAttribute("lastMatchList", lastMatchList);
    	request.setAttribute("heroLastMatch", lastMatchList.isEmpty() ? null : lastMatchList.get(0));
        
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