package kr.notice.action;

import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;

/**
 * 공지사항 목록 (일반 사용자용)
 *
 * URL:  /com/notice/list.do
 * View: /WEB-INF/views/com/notice/list.jsp
 *
 * 깡통 단계:
 *   - 더미 데이터를 Action 안에서 List<Map>으로 직접 생성
 *   - 검색/페이징 UI는 있지만 실제 동작 X
 *   - VO/DAO 없이 진행
 *
 * TODO (관리자 도메인 담당자):
 *   - NoticeVO + NoticeDAO 만들기
 *   - 검색 파라미터(searchType, keyword) 처리
 *   - 페이징 처리 (currentPage, pageSize)
 *   - request.getParameter()로 받기
 */
public class NoticeListAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        // TODO: 검색 파라미터
        // String searchType = request.getParameter("searchType"); // title/content/both
        // String keyword    = request.getParameter("keyword");
        // int currentPage   = ... ;

        // ── 더미 데이터 8건 ──
        List<Map<String, Object>> notices = new ArrayList<>();
        notices.add(notice(8, true,  "2026 시즌 정기전 일정 안내",        daysFromNow(0),   234));
        notices.add(notice(7, true,  "매너점수 정책 변경 안내",            daysFromNow(-3),  156));
        notices.add(notice(6, false, "포인트 충전 시스템 점검 공지",        daysFromNow(-7),  89));
        notices.add(notice(5, false, "신고 처리 기준 업데이트",             daysFromNow(-14), 142));
        notices.add(notice(4, false, "심판 등록 가이드 변경 안내",          daysFromNow(-21), 67));
        notices.add(notice(3, false, "5월 어플리케이션 업데이트 안내",      daysFromNow(-28), 198));
        notices.add(notice(2, false, "구장 예약 정책 개선 공지",            daysFromNow(-35), 113));
        notices.add(notice(1, false, "KICK-TREFF 베타 서비스 오픈 안내",    daysFromNow(-60), 521));

        request.setAttribute("notices",     notices);
        request.setAttribute("totalCount",  8);

        // 페이징 (깡통은 1페이지 고정)
        request.setAttribute("currentPage", 1);
        request.setAttribute("totalPages",  1);

        return "common/notice/list.jsp";
    }


    // ═══ 헬퍼 ═══
    private static Map<String, Object> notice(int num, boolean pinned, String title, Date date, int viewCount) {
        Map<String, Object> m = new HashMap<>();
        m.put("noticeNum", num);
        m.put("pinned",    pinned);
        m.put("title",     title);
        m.put("createdAt", date);
        m.put("viewCount", viewCount);
        return m;
    }

    private static Date daysFromNow(int days) {
        Calendar cal = Calendar.getInstance();
        cal.add(Calendar.DAY_OF_MONTH, days);
        return cal.getTime();
    }
}