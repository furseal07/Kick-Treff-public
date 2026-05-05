package kr.cs.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.cs.dao.NoticeDAO;
import kr.cs.vo.NoticeVO;

public class AdminNoticeUpdateFormAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        int notice_num = Integer.parseInt(request.getParameter("notice_num"));

        NoticeDAO dao = NoticeDAO.getInstance();
        NoticeVO notice = dao.getNotice(notice_num);

        request.setAttribute("notice", notice);

        return "/WEB-INF/views/cs/noticeUpdateForm.jsp";
    }
}