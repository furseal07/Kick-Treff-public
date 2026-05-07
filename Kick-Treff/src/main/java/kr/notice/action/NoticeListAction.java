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
import kr.cs.dao.NoticeDAO;
import kr.cs.vo.NoticeVO;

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

    	NoticeDAO dao = NoticeDAO.getInstance();
		List<NoticeVO> list = dao.getNoticeList(1, 10);

        request.setAttribute("notices", list);
        request.setAttribute("totalCount",  list.size());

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