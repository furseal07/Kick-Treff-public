package kr.notification.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.notification.dao.NotiDAO;
import kr.notification.vo.NotiVO;

public class NotificationRecentAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		HttpSession session = request.getSession();
		Long user_num = 
				(Long)session.getAttribute("user_num");
		
		
		if(user_num==null) {//로그인이 되지 않은 경우, 안보여지게 하기
			
		}
		
		NotiDAO dao = NotiDAO.getInstance();
		
		List<NotiVO> recent = dao.getRecentNoti(user_num);
		
		return null;
	}

}
