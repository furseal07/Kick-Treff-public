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
import kr.util.PagingUtil;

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

    	response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
    	response.setHeader("Pragma", "no-cache");
    	response.setDateHeader("Expires", 0);
    	
    	String pageNum = request.getParameter("pageNum");
		if(pageNum == null) {
			pageNum = "1";
		}

		String searchType = request.getParameter("searchType");
		String keyword = request.getParameter("keyword");

		if(searchType == null) {
			searchType = "both";
		}
		if(keyword == null) {
			keyword = "";
		}

		NoticeDAO dao = NoticeDAO.getInstance();

		int count = dao.getNoticeCount(searchType, keyword);

		String pageUrl = "list.do";

		if(keyword != null && !"".equals(keyword.trim())) {
			pageUrl += "?searchType=" + searchType + "&keyword=" + keyword;
		}

		PagingUtil page = new PagingUtil(
				Integer.parseInt(pageNum),
				count,
				10,
				10,
				pageUrl
		);

		List<NoticeVO> list = null;
		if(count > 0) {
			list = dao.getNoticeList(
					page.getStartRow(),
					page.getEndRow(),
					searchType,
					keyword
			);
		}

		request.setAttribute("notices", list);
		request.setAttribute("totalCount", count);
		request.setAttribute("page", page.getPage());

		request.setAttribute("searchType", searchType);
		request.setAttribute("keyword", keyword);

		return "common/notice/list.jsp";
	}
}