package kr.users.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.users.dao.UsersDAO;
import kr.users.vo.UsersVO;

public class FindPasswdAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

        String id = trim(request.getParameter("login_id"));
        String name = trim(request.getParameter("name"));
        String email = trim(request.getParameter("email"));
        String phone = trim(request.getParameter("phone"));

        request.setAttribute("activeTab", "pw");

        if (id.length() == 0 || name.length() == 0 || email.length() == 0 || phone.length() == 0) {
            request.setAttribute("resetReady", false);
            request.setAttribute("findPwErrorMsg", "아이디, 이름, 이메일, 전화번호를 모두 입력하세요.");
            return "users/findAccountForm.jsp";
        }

        UsersDAO dao = UsersDAO.getInstance();
        UsersVO target = dao.getPasswd(id, name, email, phone);

        if (target != null) {
            request.setAttribute("resetReady", true);
            request.setAttribute("resetKey", "verified");
            request.setAttribute("verifiedLoginId", id);
            request.setAttribute("resultMsg", "본인 확인이 완료되었습니다. 새 비밀번호를 설정하세요.");
        } else {
            request.setAttribute("resetReady", false);
            request.setAttribute("findPwErrorMsg", "입력하신 정보와 일치하는 계정을 찾지 못했습니다.");
        }

        return "users/findAccountForm.jsp";
    }

    private String trim(String value) {
        if (value == null) {
            return "";
        }

        return value.trim();
    }
}