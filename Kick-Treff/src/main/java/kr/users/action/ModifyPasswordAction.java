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

        request.setCharacterEncoding("UTF-8");

        String isLogged = trim(request.getParameter("is_logged"));

        String id = null;
        String errorUrl = null;
        String successUrl = null;

        UsersDAO dao = UsersDAO.getInstance();

        /*
         * 로그인 상태 비밀번호 변경
         * is_logged = 1
         */
        if ("1".equals(isLogged)) {
            UsersVO loginUser =
                    (UsersVO) request.getSession().getAttribute("loginUser");

            if (loginUser == null) {
                return "redirect:/users/loginUserForm.do";
            }

            id = loginUser.getLogin_id();
            errorUrl = request.getContextPath() + "/users/mypage/passwordForm.do";
            successUrl = request.getContextPath() + "/users/myPage.do";
        }

        /*
         * 비로그인 비밀번호 재설정
         * is_logged = 0
         */
        else {
            id = trim(request.getParameter("login_id"));

            if (id.length() == 0) {
                return alert(
                        request,
                        "잘못된 접근입니다.",
                        request.getContextPath() + "/users/findAccountForm.do?tab=pw"
                );
            }

            errorUrl = request.getContextPath() + "/users/findAccountForm.do?tab=pw";
            successUrl = request.getContextPath() + "/users/loginUserForm.do";
        }

        String newPasswd = trim(request.getParameter("newPasswd"));
        String newPasswdCheck = trim(request.getParameter("newPasswdCheck"));

        if (newPasswd.length() == 0 || newPasswdCheck.length() == 0) {
            return alert(request, "새 비밀번호를 입력하세요.", errorUrl);
        }

        if (!newPasswd.equals(newPasswdCheck)) {
            return alert(request, "새 비밀번호가 일치하지 않습니다.", errorUrl);
        }

        if (!isValidPassword(newPasswd)) {
            return alert(
                    request,
                    "비밀번호는 최소 8자 이상, 영문, 숫자, 특수문자를 모두 포함해야 합니다.",
                    errorUrl
            );
        }

        UsersVO target = dao.checkMember(id);

        if (target == null) {
            return alert(request, "계정을 찾을 수 없습니다.", errorUrl);
        }

        /*
         * 기존 비밀번호와 동일한지 검사
         * BCrypt 해시 형식이 깨져 있어도 서비스가 터지지 않게 방어
         */
        try {
            if (target.getPasswd() != null && BCrypt.checkpw(newPasswd, target.getPasswd())) {
                return alert(request, "기존 비밀번호와 동일한 비밀번호는 사용할 수 없습니다.", errorUrl);
            }
        } catch (IllegalArgumentException e) {
            // 기존 해시 형식 이상 시 동일성 검사는 통과시키고 새 해시로 교체
        }

        String hashedPassword = BCrypt.hashpw(newPasswd, BCrypt.gensalt());

        dao.updatePasswd(id, hashedPassword);

        /*
         * 비로그인 비밀번호 재설정 완료
         * result_view.jsp로 보내지 않고 alert 후 로그인 화면으로 이동
         */
        if ("0".equals(isLogged)) {
            return alert(
                    request,
                    "비밀번호 변경이 완료되었습니다.",
                    request.getContextPath() + "/users/loginUserForm.do"
            );
        }

        /*
         * 로그인 상태 비밀번호 변경 완료
         */
        return alert(
                request,
                "비밀번호 변경이 완료되었습니다.",
                successUrl
        );
    }

    private String trim(String value) {
        if (value == null) {
            return "";
        }

        return value.trim();
    }

    private boolean isValidPassword(String password) {
        if (password == null) {
            return false;
        }

        /*
         * 최소 8자, 영문, 숫자, 특수문자 포함
         */
        return password.matches("^(?=.*[A-Za-z])(?=.*\\d)(?=.*[^A-Za-z0-9]).{8,50}$");
    }

    private String alert(HttpServletRequest request, String message, String url) {
        request.setAttribute("notice_msg", message);
        request.setAttribute("notice_url", url);
        return "common/alert_view.jsp";
    }
}