package kr.cs.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.cs.dao.NoticeDAO;
import kr.cs.vo.NoticeVO;

public class NoticeListAction implements Action{

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		NoticeDAO dao = NoticeDAO.getInstance();
		List<NoticeVO> list = dao.getNoticeList(1, 10);
		request.setAttribute("list", list);
		
		
		return "/WEB-INF/views/cs/noticeList.jsp";
	}

}
