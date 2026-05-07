package kr.users.action;

import org.mindrot.jbcrypt.BCrypt;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.users.dao.UsersDAO;
import kr.users.vo.UsersVO;

public class ModifyPasswordAction implements Action {

	@Override
	public String execute(HttpServletRequest request,
			HttpServletResponse response) throws Exception {

		String id = request.getParameter("login_id");

		String hashedPassword =
				BCrypt.hashpw(
						request.getParameter("newPasswd"),
						BCrypt.gensalt());

		UsersDAO dao = UsersDAO.getInstance();

		dao.updatePasswd(id, hashedPassword);

		request.setAttribute("result_title", "비밀번호 변경 완료");
		request.setAttribute("result_msg", "비밀번호 변경이 완료되었습니다.");
		request.setAttribute("result_url",
				request.getContextPath()+"/main/main.do");

		return "common/result_view.jsp";
	}
}