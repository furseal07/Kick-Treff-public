package kr.team.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;

/**
 * 클럽 생성 폼 보여주기 (GET)
 *
 * URL:  /usr/team/createForm.do
 * View: /WEB-INF/views/usr/team/createForm.jsp
 *
 * 깡통 단계: 폼 화면만 출력. 제출(POST) 처리는 별도 Action에서.
 *
 * TODO (POST 구현 시):
 *   - ClubCreateAction.java 새로 만들기 (URL: /usr/team/create.do)
 *   - 1팀 정책 체크: 이미 클럽 소속이면 폼 진입 차단
 *   - 로그인 체크
 */
public class ClubCreateFormAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        // TODO: 로그인 체크
        // HttpSession session = request.getSession();
        // if (session.getAttribute("user_num") == null) {
        //     return "redirect:/com/login.do";
        // }

        // TODO: 1팀 정책 체크
        // 이미 어딘가 클럽 소속이면 클럽 생성 못 하게 막아야 함

        return "user/team/createForm.jsp";
    }
}