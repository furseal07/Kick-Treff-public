package kr.notification.action;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.notification.dao.NotiDAO;
import kr.notification.vo.NotiVO;
import kr.util.StringUtil;

public class NotificationUnreadCountAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		 HttpSession session = request.getSession();
	        Long user_num = (Long) session.getAttribute("user_num");
	 
	        Map<String, Object> mapAjax = new HashMap<String, Object>();
	 
	        if (user_num == null) {
	            mapAjax.put("result", "logout");
	            return StringUtil.parseJSON(request, mapAjax);
	        }
		
	    List<NotiVO> unreadList = NotiDAO.getInstance().getFilteredNotiCount(user_num, 0, 0);
	    
	    mapAjax.put("result", "success");
	    mapAjax.put("unreadCount", unreadList.size());
		return StringUtil.parseJSON(request, mapAjax);
	}

}
