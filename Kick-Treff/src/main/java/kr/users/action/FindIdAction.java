package kr.users.action;

import java.util.HashMap;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.users.dao.UsersDAO;
import kr.users.vo.UsersVO;
import kr.util.StringUtil;

public class FindIdAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

        Map<String, String> mapAjax = new HashMap<String, String>();

        String name = trim(request.getParameter("name"));
        String email = trim(request.getParameter("email"));
        String phone = trim(request.getParameter("phone"));

        if (name.length() == 0 || email.length() == 0 || phone.length() == 0) {
            mapAjax.put("result", "empty");
            mapAjax.put("message", "이름, 이메일, 전화번호를 모두 입력하세요.");
            return StringUtil.parseJSON(request, mapAjax);
        }

        UsersDAO dao = UsersDAO.getInstance();
        UsersVO target = dao.getId(name, email, phone);

        if (target != null) {
            String maskedId = maskLoginId(target.getLogin_id());

            mapAjax.put("result", "found");
            mapAjax.put("maskedId", maskedId);

            /*
             * 기존 JS 호환용.
             * 단, 전체 아이디가 아니라 마스킹된 아이디만 내려준다.
             */
            mapAjax.put("id", maskedId);
            mapAjax.put("message", "아이디를 찾았습니다.");
        } else {
            mapAjax.put("result", "notfound");
            mapAjax.put("message", "입력하신 정보와 일치하는 계정을 찾지 못했습니다.");
        }

        return StringUtil.parseJSON(request, mapAjax);
    }

    private String trim(String value) {
        if (value == null) {
            return "";
        }

        return value.trim();
    }

    private String maskLoginId(String loginId) {
        if (loginId == null || loginId.length() == 0) {
            return "";
        }

        int length = loginId.length();

        if (length <= 2) {
            return loginId.substring(0, 1) + "*";
        }

        if (length <= 4) {
            return loginId.substring(0, 2) + repeat("*", length - 2);
        }

        return loginId.substring(0, 3) + repeat("*", length - 3);
    }

    private String repeat(String value, int count) {
        StringBuilder sb = new StringBuilder();

        for (int i = 0; i < count; i++) {
            sb.append(value);
        }

        return sb.toString();
    }
}