package kr.util;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

public class AuthUtil {

    private AuthUtil() {}

    /**
     * 로그인 여부 확인
     * 로그인 성공 시 session에 loginUser를 저장한다는 기준
     */
    public static boolean isLogin(HttpServletRequest request) {
        HttpSession session = request.getSession(false);

        if (session == null) {
            return false;
        }

        return session.getAttribute("loginUser") != null;
    }

    /**
     * 로그인 필요 페이지에 비로그인 접근 시 공통 처리
     */
    public static String loginRequired(HttpServletRequest request) {
        HttpSession session = request.getSession();

        String contextPath = request.getContextPath(); // /Kick-Treff
        String requestUri = request.getRequestURI();   // /Kick-Treff/user/dashboard.do
        String queryString = request.getQueryString();

        /*
         * redirect:/... 방식과 맞추기 위해 contextPath를 제거하고 저장한다.
         * 예:
         * requestUri = /Kick-Treff/user/dashboard.do
         * returnUrl  = /user/dashboard.do
         */
        String returnUrl = requestUri.substring(contextPath.length());

        if (queryString != null && queryString.length() > 0) {
            returnUrl += "?" + queryString;
        }

        session.setAttribute("returnUrl", returnUrl);

        request.setAttribute("alertMsg", "로그인 후 이용 가능합니다.");
        request.setAttribute("redirectUrl", contextPath + "/users/loginForm.do");

        return "common/alert.jsp";
    }
}