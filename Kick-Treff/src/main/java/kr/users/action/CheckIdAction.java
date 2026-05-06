package kr.users.action;

import java.util.HashMap;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.users.dao.UsersDAO;
import kr.users.vo.UsersVO;
import kr.util.StringUtil;

public class CheckIdAction implements Action{

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		//전송된 데이터 반환
		String id = request.getParameter("id");
		
		UsersDAO dao = UsersDAO.getInstance();
		UsersVO user = dao.checkMember(id);
		
		Map<String,String> mapAjax = 
				          new HashMap<String,String>();
		
		System.out.println("reached!");
		if(user!=null) {//중복
			mapAjax.put("result", "duplicated");
		}else {//미중복
			mapAjax.put("result", "notFound");
		}
		
		//JSON 문자열로 변환하고 JSON 문자열을 클라이언트로
		//전송할 JSP 반환		
		return StringUtil.parseJSON(request, mapAjax);
	}

}



