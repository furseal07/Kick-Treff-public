package kr.notice.action;

import java.io.PrintWriter;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.cs.dao.NoticeDAO;
import kr.cs.vo.NoticeVO;

public class AdminNoticeWriteAction implements Action{

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		String title = request.getParameter("title");
		String content = request.getParameter("content");
		
		NoticeVO notice = new NoticeVO();
		notice.setTitle(title);
		notice.setContent(content);
		
		NoticeDAO dao = NoticeDAO.getInstance();
		dao.insertNotice(notice);
		response.setContentType("text/html;charset=utf-8");

		PrintWriter out = response.getWriter();

		out.println("<script>");
		out.println("alert('공지사항 작성이 완료되었습니다!');");
		out.println("location.href='" + request.getContextPath() + "/adm/notice/list.do';");
		out.println("</script>");

		out.close();

		return null;
}}
