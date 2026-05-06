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
 * 공지사항 관리 (관리자용)
 *
 * URL:  /adm/notice/list.do
 * View: /WEB-INF/views/adm/notice/list.jsp
 *
 * 깡통 단계:
 *   - 더미 데이터 (List<Map>)
 *   - 상태별 통계 (게시중/비공개) 포함
 *   - 검색/페이징 UI만, 실제 동작 X
 *
 * TODO (관리자 도메인 담당자):
 *   - NoticeVO + NoticeDAO 만들기
 *   - 권한 체크 (role=4 ADM 만 진입)
 *   - 검색/페이징 처리
 *   - 작성/수정/삭제 액션 별도 추가
 *      /adm/notice/createForm.do
 *      /adm/notice/create.do
 *      /adm/notice/editForm.do
 *      /adm/notice/edit.do
 *      /adm/notice/delete.do
 *      /adm/notice/toggleStatus.do  (게시중/비공개 토글)
 */
public class AdmNoticeListAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        // TODO: 관리자 권한 체크
        // HttpSession session = request.getSession();
        // Integer role = (Integer) session.getAttribute("role");
        // if (role == null || role != 4) {
        //     return "redirect:/com/main.do";
        // }

        // ── 더미 데이터 8건 (status 추가) ──
        // status: 1 = 게시중, 0 = 비공개
        List<Map<String, Object>> notices = new ArrayList<>();
        notices.add(notice(8, 1, true,  "2026 시즌 정기전 일정 안내",        daysFromNow(0),   234));
        notices.add(notice(7, 1, true,  "매너점수 정책 변경 안내",            daysFromNow(-3),  156));
        notices.add(notice(6, 0, false, "[임시] 6월 점검 공지 (작성중)",       daysFromNow(-2),  0));
        notices.add(notice(5, 1, false, "포인트 충전 시스템 점검 공지",        daysFromNow(-7),  89));
        notices.add(notice(4, 1, false, "신고 처리 기준 업데이트",             daysFromNow(-14), 142));
        notices.add(notice(3, 0, false, "[비공개] 내부 검토용 공지",           daysFromNow(-18), 5));
        notices.add(notice(2, 1, false, "심판 등록 가이드 변경 안내",          daysFromNow(-21), 67));
        notices.add(notice(1, 1, false, "5월 어플리케이션 업데이트 안내",      daysFromNow(-28), 198));

        // ── 통계 ──
        int total      = notices.size();
        int published  = 0;
        int hidden     = 0;
        for (Map<String, Object> n : notices) {
            if ((Integer) n.get("status") == 1) published++;
            else hidden++;
        }

        request.setAttribute("notices",        notices);
        request.setAttribute("totalCount",     total);
        request.setAttribute("publishedCount", published);
        request.setAttribute("hiddenCount",    hidden);

        // 페이징 (깡통은 1페이지 고정)
        request.setAttribute("currentPage", 1);
        request.setAttribute("totalPages",  1);

        return "adm/notice/list.jsp";
    }


    // ═══ 헬퍼 ═══
    private static Map<String, Object> notice(int num, int status, boolean pinned,
                                              String title, Date date, int viewCount) {
        Map<String, Object> m = new HashMap<>();
        m.put("noticeNum", num);
        m.put("status",    status);   // 1=게시중, 0=비공개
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