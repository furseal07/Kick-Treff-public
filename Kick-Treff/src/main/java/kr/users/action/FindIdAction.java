package kr.users.action;

import java.util.HashMap;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.users.dao.UsersDAO;
import kr.users.vo.UsersVO;
import kr.util.StringUtil;

public class FindIdAction implements Action{

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		Map<String,String> mapAjax = new HashMap<String,String>();
		
		String name = request.getParameter("name");
		
		String email = request.getParameter("email");
		
		String phone = request.getParameter("phone");
		
		UsersDAO dao = UsersDAO.getInstance();
		UsersVO targ = dao.getId(name, email, phone);
		
		if(targ != null)
		{ //해당 유저가 존재하지 않음
			mapAjax.put("result", "found");
			mapAjax.put("id", targ.getLogin_id());
		}
		else
		{
			mapAjax.put("result", "notfound");
		}

		
		return StringUtil.parseJSON(request, mapAjax);
	}

}
