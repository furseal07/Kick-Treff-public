package kr.notice.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.cs.dao.NoticeDAO;
import kr.cs.vo.NoticeVO;

public class AdminNoticeUpdateAction implements Action{

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		int notice_num = Integer.parseInt(request.getParameter("notice_num"));
		String title = request.getParameter("title");
		String content = request.getParameter("content");
		
		NoticeVO notice = new NoticeVO();
		notice.setNotice_num(notice_num);
		notice.setTitle(title);
		notice.setContent(content);
		
		NoticeDAO dao = NoticeDAO.getInstance();
		dao.updateNotice(notice);
		
		
		return "redirect:/adm/noticeDetail.do?notice_num="+notice_num;
	}

}
