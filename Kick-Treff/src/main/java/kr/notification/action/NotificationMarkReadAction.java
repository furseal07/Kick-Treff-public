package kr.notification.action;

import java.util.HashMap;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.notification.dao.NotiDAO;
import kr.util.StringUtil;

public class NotificationMarkReadAction implements Action{

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		 HttpSession session = request.getSession();
	        Long user_num = (Long) session.getAttribute("user_num");
	 
	        Map<String, String> mapAjax = new HashMap<String, String>();
	 
	        if (user_num == null) {
	            mapAjax.put("result", "logout");
	            return StringUtil.parseJSON(request, mapAjax);
	        }
		
	        try
	        {
	        	long noti_num = Long.parseLong(request.getParameter("id"));
	        	NotiDAO.getInstance().markRead(noti_num, user_num);
	        	mapAjax.put("result", "success");
	        	
	        }
	        catch(Exception e)
	        {
	        	mapAjax.put("result", "error");
	        }
		
		return StringUtil.parseJSON(request, mapAjax);
	}

}
