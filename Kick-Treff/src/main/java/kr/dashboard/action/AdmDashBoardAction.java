package kr.dashboard.action;

import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;

/**
 * 관리자 대시보드 액션 (깡통)
 *
 * URL:  /adm/dashboard.do
 * View: /WEB-INF/views/adm/dashboard.jsp
 *
 * 깡통 단계:
 *   - 모든 데이터 더미 (Action 안에서 직접 Map으로 생성)
 *   - VO/DAO 없이 진행
 *   - 추후 ADM 도메인 담당자가 DAO 만들면 이 Action도 수정
 *
 * TODO:
 *   - 로그인/권한 체크 (관리자 role=4 만 진입)
 *   - DAO 호출로 더미 교체
 */
public class AdmDashBoardAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        // TODO: 권한 체크
        // HttpSession session = request.getSession();
        // Integer role = (Integer) session.getAttribute("role");
        // if (role == null || role != 4) {
        //     return "redirect:/com/main.do";
        // }

        // ── 1. WELCOME BANNER ──
        request.setAttribute("adminName",        "관리자");
        request.setAttribute("operatingDays",    315);
        request.setAttribute("operatingSinceDate", "2024.06.01");

        // ── 2. 처리 대기 ──
        request.setAttribute("pendingReportCount",  3);
        request.setAttribute("pendingInquiryCount", 5);

        // ── 3. 운영 통계 (5분할) ──
        Map<String, Object> stats = new LinkedHashMap<>();
        stats.put("totalUsers",   buildStat("총 회원",   "1,247", "+12", "today"));
        stats.put("totalClubs",   buildStat("총 클럽",   "89",    "+2",  "this week"));
        stats.put("totalMatches", buildStat("총 매치",   "342",   "+5",  "this week"));
        stats.put("totalRevenue", buildStat("총 매출",   "12,500P", "+500", "today"));
        stats.put("churnRate",    buildStat("이탈률",    "8.3%",  "-0.5%", "vs last month"));
        request.setAttribute("stats", stats);

        // ── 4. 신규 가입 회원 ──
        List<Map<String, Object>> newUsers = new ArrayList<>();
        newUsers.add(user(101, "박지성",  "kicker01",  daysFromNow(0)));
        newUsers.add(user(102, "김연아",  "skater02",  daysFromNow(0)));
        newUsers.add(user(103, "손흥민",  "tottenham", daysFromNow(-1)));
        newUsers.add(user(104, "이강인",  "lkin19",    daysFromNow(-1)));
        newUsers.add(user(105, "황희찬",  "wolves11",  daysFromNow(-2)));
        request.setAttribute("newUsers", newUsers);

        // ── 5. 최근 매치 ──
        List<Map<String, Object>> recentMatches = new ArrayList<>();
        recentMatches.add(match(201, "서울FC vs 강남UTD",   "월드컵경기장",     daysFromNow(6),  "예정"));
        recentMatches.add(match(202, "한강FC vs 마포킥",     "잠실종합운동장",   daysFromNow(5),  "예정"));
        recentMatches.add(match(203, "독수리FC vs 레드스타", "강남실내풋살장",   daysFromNow(4),  "예정"));
        recentMatches.add(match(204, "서울FC 3:1 마포킥",    "월드컵경기장",     daysFromNow(-1), "완료"));
        recentMatches.add(match(205, "한강FC 2:2 강남UTD",   "잠실종합운동장",   daysFromNow(-3), "완료"));
        request.setAttribute("recentMatches", recentMatches);

        // ── 6. 최근 공지사항 ──
        List<Map<String, Object>> notices = new ArrayList<>();
        notices.add(notice(301, "2026 시즌 정기전 일정 안내",         daysFromNow(0)));
        notices.add(notice(302, "매너점수 정책 변경 안내",            daysFromNow(-3)));
        notices.add(notice(303, "포인트 충전 시스템 점검 공지",        daysFromNow(-7)));
        notices.add(notice(304, "신고 처리 기준 업데이트",             daysFromNow(-14)));
        request.setAttribute("notices", notices);

        return "adm/dashboard.jsp";
    }


    // ═══ 헬퍼 메서드 ═══

    private static Map<String, Object> buildStat(String label, String value, String change, String period) {
        Map<String, Object> m = new HashMap<>();
        m.put("label",  label);
        m.put("value",  value);
        m.put("change", change);
        m.put("period", period);
        return m;
    }

    private static Map<String, Object> user(int num, String nickname, String loginId, Date createdAt) {
        Map<String, Object> m = new HashMap<>();
        m.put("userNum",   num);
        m.put("nickname",  nickname);
        m.put("loginId",   loginId);
        m.put("createdAt", createdAt);
        return m;
    }

    private static Map<String, Object> match(int num, String title, String venue, Date date, String status) {
        Map<String, Object> m = new HashMap<>();
        m.put("matchNum", num);
        m.put("title",    title);
        m.put("venue",    venue);
        m.put("date",     date);
        m.put("status",   status);
        return m;
    }

    private static Map<String, Object> notice(int num, String title, Date date) {
        Map<String, Object> m = new HashMap<>();
        m.put("noticeNum", num);
        m.put("title",     title);
        m.put("date",      date);
        return m;
    }

    private static Date daysFromNow(int days) {
        Calendar cal = Calendar.getInstance();
        cal.add(Calendar.DAY_OF_MONTH, days);
        return cal.getTime();
    }
}