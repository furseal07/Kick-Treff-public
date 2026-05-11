package kr.notice.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.cs.dao.NoticeDAO;
import kr.cs.vo.NoticeVO;
import kr.util.PagingUtil;

public class AdmNoticeListAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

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

		request.setAttribute("count", count);
		request.setAttribute("list", list);
		request.setAttribute("page", page.getPage());
		request.setAttribute("searchType", searchType);
		request.setAttribute("keyword", keyword);

		return "adm/notice/list.jsp";
	}
}