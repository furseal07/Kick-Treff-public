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
		return "redirect:/cs/noticeList.do";
	}

}
