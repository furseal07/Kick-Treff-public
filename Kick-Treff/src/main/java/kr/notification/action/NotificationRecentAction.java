package kr.notification.action;

import java.util.ArrayList;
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

public class NotificationRecentAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		HttpSession session = request.getSession();
		Long user_num = 
				(Long)session.getAttribute("user_num");
		
		Map<String,Object> mapAjax = new HashMap<String,Object>();
		
		if(user_num==null) {//로그인이 되지 않은 경우, 안보여지게 하기
		mapAjax.put("result", "logout");
		return StringUtil.parseJSON(request, mapAjax);
		}
		
		NotiDAO dao = NotiDAO.getInstance();
		
		List<NotiVO> recent = dao.getRecentNoti(user_num);
		List<NotiVO> unreadList = dao.getFilteredNotiCount(user_num, 0, 0);
		
		List<Map<String, Object>> notifications = new ArrayList<Map<String,Object>>();
		
		for(NotiVO n : recent)
		{
			Map<String, Object> item = new HashMap<String,Object>();
			
			item.put("id", n.getNotification_num());
			item.put("type", typeLabel(n.getNotification_type()));
			item.put("message", n.getContent());
			item.put("isRead", n.getIs_read() == 1);
			item.put("createdAt",n.getCreated_at());
			item.put("link", n.getLink_url());
			notifications.add(item);
		}
		mapAjax.put("result", "success");
		mapAjax.put("unreadCount", unreadList.size());
		mapAjax.put("notifications", notifications);
		
		return StringUtil.parseJSON(request, mapAjax);
	}
	
	private String typeLabel(int type)
	{
		switch(type)
		{
		case 1:
			return "TEAM";
		case 2:
			return "MATCH";
		case 3:
			return "COMMUNITY";
		case 4:
			return "Rank";
		case 5: return "CLUBNOTICE";  // 기존 클럽공지
		case 6: return "CHAT";        // 채팅
		default:
			return "MATCH";
			
		}
	}
	
}