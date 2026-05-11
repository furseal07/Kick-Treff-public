package kr.notice.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.cs.dao.NoticeDAO;

public class AdminNoticeDeleteAction implements Action{

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		int notice_num = Integer.parseInt(request.getParameter("notice_num"));
		
		NoticeDAO dao = NoticeDAO.getInstance();
		dao.deleteNotice(notice_num);
		request.setAttribute("notice_msg", "삭제가 완료되었습니다.");
		request.setAttribute("notice_url",
				request.getContextPath()+"/adm/notice/list.do");

		return "/notice/noticeDelete.jsp";
	}

}
