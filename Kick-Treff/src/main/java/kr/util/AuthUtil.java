package kr.util;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

public class AuthUtil {

    private AuthUtil() {}

    public static boolean isLogin(HttpServletRequest request) {
        HttpSession session = request.getSession(false);

        if (session == null) {
            return false;
        }

        return session.getAttribute("user_num") != null;
    }

    public static int getLoginUserNum(HttpServletRequest request) {
        HttpSession session = request.getSession(false);

        if (session == null) {
            return 0;
        }

        Object value = session.getAttribute("user_num");

        if (value instanceof Long) {
            return ((Long)value).intValue();
        }

        if (value instanceof Integer) {
            return ((Integer)value).intValue();
        }

        if (value instanceof String) {
            try {
                return Integer.parseInt((String)value);
            } catch (NumberFormatException e) {
                return 0;
            }
        }

        return 0;
    }

    public static String loginRequired(HttpServletRequest request) {
        HttpSession session = request.getSession();

        String contextPath = request.getContextPath();
        String requestUri = request.getRequestURI();
        String queryString = request.getQueryString();

        String returnUrl = requestUri.substring(contextPath.length());

        if (queryString != null && queryString.length() > 0) {
            returnUrl += "?" + queryString;
        }

        session.setAttribute("returnUrl", returnUrl);

        request.setAttribute("alertMsg", "로그인 후 이용 가능합니다.");
        request.setAttribute("redirectUrl", contextPath + "/users/loginUserForm.do");

        return "common/alert.jsp";
    }
}