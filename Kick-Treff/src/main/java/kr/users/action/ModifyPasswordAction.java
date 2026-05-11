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

		String isLogged = request.getParameter("is_logged");

		String id = null;

		// 로그인 상태 비밀번호 변경
		if ("1".equals(isLogged)) {

			UsersVO loginUser =
					(UsersVO)request.getSession()
									.getAttribute("loginUser");

			if(loginUser == null) {
				return "redirect:/users/loginUserForm.do";
			}

			id = loginUser.getLogin_id();

		}
		// 비로그인 비밀번호 재설정
		else {

			id = request.getParameter("login_id");

			if(id == null || id.trim().isEmpty()) {
				request.setAttribute("result_title", "오류");
				request.setAttribute("result_msg",
						"잘못된 접근입니다.");

				request.setAttribute("result_url",
						request.getContextPath()
						+ "/users/findAccountForm.do?tab=pw");

				return "common/result_view.jsp";
			}
		}

		// 새 비밀번호 암호화
		String hashedPassword =
				BCrypt.hashpw(
						request.getParameter("newPasswd"),
						BCrypt.gensalt());

		UsersDAO dao = UsersDAO.getInstance();

		// 비밀번호 변경
		dao.updatePasswd(id, hashedPassword);

		request.setAttribute("result_title",
				"비밀번호 변경 완료");

		request.setAttribute("result_msg",
				"비밀번호가 정상적으로 변경되었습니다.");

		// 이동 경로 분기
		if ("0".equals(isLogged)) {

			request.setAttribute("result_url",
					request.getContextPath()
					+ "/users/loginUserForm.do");

		} else {

			request.setAttribute("result_url",
			        request.getContextPath()
			        + "/users/myPage.do");
		}

		return "common/result_view.jsp";
	}
} 