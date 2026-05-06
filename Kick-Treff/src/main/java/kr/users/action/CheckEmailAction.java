package kr.users.action;

import java.util.HashMap;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.users.dao.UsersDAO;
import kr.util.StringUtil;

public class CheckEmailAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		String email = request.getParameter("email");
		
		UsersDAO dao = UsersDAO.getInstance();
		boolean exist = dao.checkEmail(email);
		
		Map<String,String> mapAjax = 
		          new HashMap<String,String>();
		
		if(exist == true)
		{
			mapAjax.put("result", "duplicated");
		}
		else
		{
			mapAjax.put("result", "notFound");
		}
		return StringUtil.parseJSON(request, mapAjax);
	
	}

}

