package kr.users.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.users.dao.UsersDAO;
import kr.users.vo.UsersVO;

public class FindPasswdAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

		String id = request.getParameter("login_id");
		String name = request.getParameter("name");
		String email = request.getParameter("email");
		String phone = request.getParameter("phone");

		UsersDAO dao = UsersDAO.getInstance();
		UsersVO targ = dao.getPasswd(id, name, email, phone);

		request.setAttribute("activeTab", "pw");

		if(targ != null) { // 해당 유저 존재
			request.setAttribute("resetReady", true);
			request.setAttribute("resetKey", "aasd");
			request.setAttribute("verifiedLoginId", id);
		} else {
			request.setAttribute("resetReady", false);
		}

		return "users/findAccountForm.jsp";
	}
}