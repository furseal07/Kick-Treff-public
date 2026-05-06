package kr.match.action;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;

/**
 * 매치 목록 (일반 사용자용)
 *
 * URL:  /com/match/list.do
 * View: /WEB-INF/views/com/match/list.jsp
 *
 * 깡통 단계:
 *   - 더미 데이터를 List<Map>으로 직접 (VO/DAO 없음)
 *   - 필터/검색/페이징 UI는 있지만 실제 동작 X
 *   - Featured 1건 + 카드 그리드 6건
 *
 * TODO (매치 도메인 담당자):
 *   - MatchVO + MatchDAO + StadiumDAO + ClubDAO 조인 처리
 *   - 필터 파라미터 처리 (sport, status, region, date, tier)
 *   - 검색 처리 (keyword)
 *   - 페이징
 *   - 각 카드의 매치 신청 / 상세 보기 액션 별도
 *      /usr/match/apply.do
 *      /com/match/detail.do?matchNum=N
 *      /usr/match/createForm.do (매치 개설은 로그인 필요)
 */
public class MatchListAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        // ── 통계 (사이드바 표시용) ──
        Map<String, Integer> statusCounts = new HashMap<>();
        statusCounts.put("recruiting", 14);
        statusCounts.put("confirmed",  8);
        statusCounts.put("done",       62);
        statusCounts.put("cancelled",  3);
        request.setAttribute("statusCounts", statusCounts);

        // ── Featured 매치 (이번 주 주목) ──
        Map<String, Object> featured = new HashMap<>();
        featured.put("matchNum",       100);
        featured.put("homeClubName",   "서울 유나이티드");
        featured.put("homeClubLogo",   "🔵");
        featured.put("awayClubName",   null);  // 모집중
        featured.put("awayClubLogo",   "?");
        featured.put("dateLabel",      "05.10 (토) 14:00");
        featured.put("venueLabel",     "월드컵경기장 제1구장");
        featured.put("playFormat",     "11vs11");
        featured.put("tierLabel",      "Silver ~ Gold");
        featured.put("tierClass",      "silver");
        featured.put("confirmedCount", 7);
        featured.put("teamSize",       11);
        featured.put("availableCount", 4);
        request.setAttribute("featured", featured);

        // ── 매치 카드 그리드 (4가지 상태 다 포함) ──
        List<Map<String, Object>> matches = new ArrayList<>();

        // 1. 모집중 (축구)
        matches.add(card(101, "recruiting", "⚽ 축구 · 11v11",
                "Silver+", "silver",
                "서울 FC", "🔵", null, "?",
                "05.10 (토) 14:00",
                "월드컵경기장 · 마포구",
                "☁ 구름 많음 22°C",
                "7/11"));

        // 2. 모집중 (풋살)
        matches.add(card(102, "recruiting", "🥅 풋살 · 5v5",
                "Diamond 이하", "lime",
                "번개풋살팀", "⚡", null, "?",
                "05.10 (토) 19:00",
                "강남실내풋살 · 강남구",
                "🏠 실내 경기장",
                "3/5"));

        // 3. 확정 (축구)
        matches.add(card(103, "confirmed", "⚽ 축구 · 11v11",
                "Bronze ~ Silver", "silver",
                "마포 킥킥", "🟠", "한강 FC", "🔴",
                "05.11 (일) 10:00",
                "한강공원풋살장 · 마포구",
                "☀ 맑음 25°C",
                "20/22"));

        // 4. 확정 (풋살)
        matches.add(card(104, "confirmed", "🥅 풋살 · 5v5",
                "Gold+", "gold",
                "독수리 FC", "🦅", "레드스타", "⭐",
                "05.12 (월) 20:00",
                "잠실풋살센터 · 송파구",
                "🏠 실내 경기장",
                "10/10"));

        // 5. 종료 (점수 표시)
        Map<String, Object> doneMatch = card(105, "done", "⚽ 축구 · 11v11",
                "Silver", "silver",
                "서울 FC", "🔵", "강남 UTD", "💚",
                "05.04 (월) 15:00",
                "월드컵경기장 · 마포구",
                "✅ 경기 종료",
                null);
        doneMatch.put("scoreLabel", "3:1");
        matches.add(doneMatch);

        // 6. 취소
        matches.add(card(106, "cancelled", "🥅 풋살 · 5v5",
                "Bronze 이상", "bronze",
                "푸른돌고래", "🐬", "보라매FC", "💜",
                "05.07 (목) 19:00",
                "보라매풋살장 · 동작구",
                "❌ 우천 취소",
                null));

        request.setAttribute("matches",     matches);
        request.setAttribute("totalCount",  22);

        // 페이징 (깡통은 1페이지)
        request.setAttribute("currentPage", 1);
        request.setAttribute("totalPages",  1);

        return "common/match/list.jsp";
    }


    // ═══ 헬퍼 ═══
    private static Map<String, Object> card(int num, String status, String sport,
                                            String tierLabel, String tierClass,
                                            String homeName, String homeLogo,
                                            String awayName, String awayLogo,
                                            String dateLabel, String venueLabel, String extraLabel,
                                            String slotLabel) {
        Map<String, Object> m = new HashMap<>();
        m.put("matchNum",     num);
        m.put("status",       status);   // recruiting/confirmed/done/cancelled
        m.put("sport",        sport);
        m.put("tierLabel",    tierLabel);
        m.put("tierClass",    tierClass);
        m.put("homeClubName", homeName);
        m.put("homeClubLogo", homeLogo);
        m.put("awayClubName", awayName);
        m.put("awayClubLogo", awayLogo);
        m.put("dateLabel",    dateLabel);
        m.put("venueLabel",   venueLabel);
        m.put("extraLabel",   extraLabel);
        m.put("slotLabel",    slotLabel);  // "7/11" 형식, null 가능
        return m;
    }
}