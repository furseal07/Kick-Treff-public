package kr.users.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.users.dao.UsersDAO;
import kr.users.vo.UsersVO;

public class LoginUserAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		
	
		String id = request.getParameter("login_id");
		String passwd = request.getParameter("passwd");
		
		
		
		UsersDAO dao = UsersDAO.getInstance();
		UsersVO vo = dao.checkMember(id);
		boolean check = false;
		
		if(vo!= null)
		{
			//비밀번호 체크
			check = vo.isCheckedPassword(passwd);
			//정지회원의 경우 상태 표시
			request.setAttribute("status", vo.getStatus());
		}
		
		//로그인 성공
		if (check)
		{
			  if (vo.getStatus() == 2 || vo.getStatus() == 3) {
		            request.setAttribute("status", vo.getStatus());
		            return "users/login.jsp"; // 
		        }
			HttpSession session = request.getSession();
			session.setAttribute("loginUser", vo);
			return "redirect:/main/main.do";
			
		}
		
		
		return "users/login.jsp";
	}

}

