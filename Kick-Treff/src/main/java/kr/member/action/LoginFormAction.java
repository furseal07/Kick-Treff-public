package kr.member.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;

/**
 * 로그인 폼 보여주기 (GET)
 *
 * URL:  /com/loginForm.do
 * View: /WEB-INF/views/com/login.jsp
 *
 * 깡통 단계: 폼 화면만 출력. 실제 로그인 처리(POST)는 별도 Action.
 *
 * TODO (회원 도메인 담당자):
 *   - LoginAction.java 새로 만들기 (URL: /com/login.do)
 *   - 세션에 loginUser 저장
 *   - 권한별 리다이렉트 (USR/LDR → 메인, REF → /ref/dashboard.do, ADM → /adm/dashboard.do)
 */
public class LoginFormAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        // 이미 로그인 상태면 메인으로
        // if (request.getSession().getAttribute("loginUser") != null) {
        //     return "redirect:/com/main.do";
        // }

        return "common/login.jsp";
    }
}