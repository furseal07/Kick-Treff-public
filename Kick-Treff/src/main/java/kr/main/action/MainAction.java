package kr.main.action;

import java.time.LocalDate;
import java.time.LocalTime;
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
    	    m.put("dateLabel",    formatMainMatchDateTime(match));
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
        
     // ═══════════════════════════════════════════════
     // 2. RANKING — TOP 10
     // 개인: 골 / 어시 / MOM / 매너
     // 팀: 골 / MOM
     // ═══════════════════════════════════════════════

     String option = request.getParameter("option");
     String option2 = request.getParameter("moption");

     if (option == null || option.trim().isEmpty()) {
         option = "goal";
     }

     if (option2 == null || option2.trim().isEmpty()) {
         option2 = "individual";
     }

     // 개인/팀 값 방어
     if (!"individual".equals(option2) && !"team".equals(option2)) {
         option2 = "individual";
     }

     // 팀 랭킹에서는 어시/매너 탭을 사용하지 않음
     if ("team".equals(option2)) {
         if (!"goal".equals(option) && !"mom".equals(option)) {
             option = "goal";
         }
     }

     // 개인 랭킹에서는 골/어시/MOM/매너만 허용
     if ("individual".equals(option2)) {
         if (!"goal".equals(option)
                 && !"assist".equals(option)
                 && !"mom".equals(option)
                 && !"manner".equals(option)) {
             option = "goal";
         }
     }

     // JSP에서 param이 아니라 정리된 값을 쓰도록 내려줌
     request.setAttribute("selectedRankingOption", option);
     request.setAttribute("selectedRankingMode", option2);

     RecordDAO recordDAO = RecordDAO.getInstance();

     if ("team".equals(option2)) {

         if ("goal".equals(option)) {
             List<RecordVO> GoalTOPteam = recordDAO.getGoalsTopByTeam();
             request.setAttribute("rankingGoal", GoalTOPteam);
         } else if ("mom".equals(option)) {
             List<RecordVO> MomTOPteam = recordDAO.getMOMTopteam();
             request.setAttribute("rankingMom", MomTOPteam);
         }

     } else {

         if ("goal".equals(option)) {
             List<RecordVO> GoalTOP = recordDAO.getGoalsTop();
             request.setAttribute("rankingGoal", GoalTOP);
         } else if ("assist".equals(option)) {
             List<RecordVO> AssistTOP = recordDAO.getAssistTop();
             request.setAttribute("rankingAssist", AssistTOP);
         } else if ("mom".equals(option)) {
             List<RecordVO> MomTOP = recordDAO.getMOMTop();
             request.setAttribute("rankingMom", MomTOP);
         } else if ("manner".equals(option)) {
             List<RecordVO> MannerTOP = recordDAO.getMannerTop();
             request.setAttribute("rankingManner", MannerTOP);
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
       
       // 메인 화면용 경기 상태 계산
       for (MatchListVO vo : matchList) {
    	    applyMainScheduleStatus(vo);
    	}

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
    
    private String formatMainMatchDateTime(MatchListVO match) {
        if (match == null) {
            return "";
        }

        String date = match.getRes_date() == null ? "" : match.getRes_date().toString();
        String time = formatMainMatchTime(match.getRes_time());

        if (date.isEmpty()) {
            return time;
        }

        if (time.isEmpty()) {
            return date;
        }

        return date + " " + time;
    }

    private String formatMainMatchTime(String resTime) {
        if (resTime == null) {
            return "";
        }

        String time = resTime.trim();

        /*
         * DB에 1921처럼 4자리 숫자로 저장된 경우
         * 화면에는 19:21 형식으로 출력
         */
        if (time.matches("\\d{4}")) {
            return time.substring(0, 2) + ":" + time.substring(2, 4);
        }

        /*
         * 이미 19:21처럼 저장되어 있거나
         * 19:00-21:00 같은 다른 형식이면 그대로 출력
         */
        return time;
    }
    
    private void applyMainScheduleStatus(MatchListVO vo) {
        if (vo == null) return;

        // matches.status 기준 우선 처리
        // 3: 경기 완료, 4: 취소
        if (vo.getStatus() == 4) {
            vo.setMainStatusLabel("취소");
            vo.setMainStatusClass("cancel");
            return;
        }

        if (vo.getStatus() == 3) {
            vo.setMainStatusLabel("종료");
            vo.setMainStatusClass("done");
            return;
        }

        if (vo.getRes_date() == null) {
            vo.setMainStatusLabel("예정");
            vo.setMainStatusClass("upcoming");
            return;
        }

        LocalDate matchDate = vo.getRes_date().toLocalDate();
        LocalDate today = LocalDate.now();

        if (matchDate.isBefore(today)) {
            vo.setMainStatusLabel("종료");
            vo.setMainStatusClass("done");
            return;
        }

        if (matchDate.isAfter(today)) {
            vo.setMainStatusLabel("예정");
            vo.setMainStatusClass("upcoming");
            return;
        }

        // 오늘 경기인 경우 시간 기준으로 예정/진행중/종료 판단
        LocalTime now = LocalTime.now();

        LocalTime startTime = getStartTime(vo.getRes_time());
        LocalTime endTime = getEndTime(vo.getRes_time(), startTime);

        if (!now.isBefore(startTime) && now.isBefore(endTime)) {
            vo.setMainStatusLabel("진행중");
            vo.setMainStatusClass("live");
        } else if (now.isBefore(startTime)) {
            vo.setMainStatusLabel("예정");
            vo.setMainStatusClass("upcoming");
        } else {
            vo.setMainStatusLabel("종료");
            vo.setMainStatusClass("done");
        }
    }

    private LocalTime getStartTime(String resTime) {
        String digits = normalizeTimeDigits(resTime);

        if (digits.length() >= 2) {
            return hourToTime(parseHour(digits.substring(0, 2)), false);
        }

        return LocalTime.of(0, 0);
    }

    private LocalTime getEndTime(String resTime, LocalTime startTime) {
        String digits = normalizeTimeDigits(resTime);
        int endHour;

        // 현재 프로젝트 예약값은 "1012" 형태
        // 예: 10시~12시
        if (digits.length() == 4) {
            endHour = parseHour(digits.substring(2, 4));
            return hourToTime(endHour, true);
        }

        // 혹시 "10:00~12:00" 형태가 들어온 경우
        if (digits.length() >= 8) {
            endHour = parseHour(digits.substring(4, 6));
            return hourToTime(endHour, true);
        }

        return startTime.plusHours(2);
    }

    private String normalizeTimeDigits(String resTime) {
        if (resTime == null) return "";
        return resTime.replaceAll("[^0-9]", "");
    }

    private int parseHour(String value) {
        try {
            return Integer.parseInt(value);
        } catch (Exception e) {
            return 0;
        }
    }

    private LocalTime hourToTime(int hour, boolean isEndTime) {
        if (hour >= 24) {
            return LocalTime.of(23, 59, 59);
        }

        if (hour < 0) {
            hour = 0;
        }

        return LocalTime.of(hour, 0);
    }
}