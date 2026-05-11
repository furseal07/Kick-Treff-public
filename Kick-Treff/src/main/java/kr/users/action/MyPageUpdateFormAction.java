package kr.users.action;

import java.util.HashMap;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import kr.controller.Action;
import kr.users.dao.MyPageUpdateDAO;
import kr.users.vo.MyPageUpdateVO;
import kr.util.AuthUtil;
import kr.util.StringUtil;

/**
 * 프로필 수정 화면 출력 + 닉네임 중복 확인 AJAX
 *
 * URL:
 * - /user/mypage/updateForm.do
 * - /user/mypage/updateForm.do?mode=checkNickname
 */
public class MyPageUpdateFormAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
        request.setCharacterEncoding("UTF-8");

        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int userNum = AuthUtil.getLoginUserNum(request);

        if (userNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        String mode = request.getParameter("mode");

        if ("checkNickname".equals(mode)) {
            return checkNickname(request, userNum);
        }

        MyPageUpdateDAO dao = MyPageUpdateDAO.getInstance();
        MyPageUpdateVO profile = dao.getProfileForUpdate(userNum);

        if (profile == null) {
            request.setAttribute("alertMsg", "회원 정보를 찾을 수 없습니다. 다시 로그인해주세요.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/users/loginUserForm.do");
            return "common/alert.jsp";
        }

        request.setAttribute("profile", profile);

        return "users/myPageUpdateForm.jsp";
    }

    private String checkNickname(HttpServletRequest request, int userNum) throws Exception {
        String nickname = trim(request.getParameter("nickname"));

        Map<String, String> mapAjax = new HashMap<String, String>();

        if (nickname.length() == 0) {
            mapAjax.put("result", "invalid");
            mapAjax.put("message", "닉네임을 입력하세요.");
            return StringUtil.parseJSON(request, mapAjax);
        }

        if (!isValidNickname(nickname)) {
            mapAjax.put("result", "invalid");
            mapAjax.put("message", "닉네임은 한글, 영문, 숫자 2~20자로 입력하세요.");
            return StringUtil.parseJSON(request, mapAjax);
        }

        boolean duplicated = MyPageUpdateDAO.getInstance().isNicknameDuplicated(nickname, userNum);

        if (duplicated) {
            mapAjax.put("result", "duplicated");
            mapAjax.put("message", "이미 사용 중인 닉네임입니다.");
        } else {
            mapAjax.put("result", "notFound");
            mapAjax.put("message", "사용 가능한 닉네임입니다.");
        }

        return StringUtil.parseJSON(request, mapAjax);
    }

    private boolean isValidNickname(String nickname) {
        return nickname.matches("^[가-힣a-zA-Z0-9]{2,20}$");
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }
}
