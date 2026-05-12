package kr.notification.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.notification.dao.NotiDAO;
import kr.notification.vo.NotiVO;

public class NotificationListAction implements Action{

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		HttpSession session = request.getSession();
		Long user_num = 
				(Long)session.getAttribute("user_num");
		if(user_num==null) {//로그인이 되지 않은 경우
			return "redirect:/users/loginUserForm.do";
		}
		
		NotiDAO dao = NotiDAO.getInstance();
		
		String readParam = request.getParameter("read");
		String typeParam = request.getParameter("type");
		String sort = request.getParameter("sort");
		String keyword = request.getParameter("keyword");

		// ===== read 변환 =====
		Integer read = Integer.MAX_VALUE; // null = 전체

		if ("unread".equals(readParam)) {
		    read = 0;
		} else if ("read".equals(readParam)) {
		    read = 1;
		}

		// ===== type 변환 =====
		int type = Integer.MAX_VALUE;

		if ("club".equals(typeParam)) {
		    type = 1;
		} else if ("match".equals(typeParam)) {
		    type = 2;
		} else if ("notice".equals(typeParam)) {
		    type = 3;
		} else if ("point".equals(typeParam)) {
		    type = 4;
		}
		
		List<NotiVO> list = dao.getFilteredNotiCount(user_num, 0, 0);
		
		request.setAttribute("notifications", list);
		request.setAttribute("totalCount", dao.getAllNoti(user_num));
		
		
		return "user/notification/notificationList.jsp";
	}

}
