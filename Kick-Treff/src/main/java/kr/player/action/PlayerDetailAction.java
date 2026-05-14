package kr.player.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.player.dao.PlayerDAO;
import kr.player.vo.PlayerDetailVO;
import kr.util.AuthUtil;

/**
 * 사용자 대시보드 - 선수 상세 화면 Action
 *
 * URL:
 * /user/player/detail.do?userNum=상대회원번호
 *
 * 담당 기능:
 * - 로그인 검증
 * - 심판/관리자 접근 차단
 * - 대상 선수 번호 검증
 * - 선수 상세 정보 조회
 * - 본인과의 채팅 차단
 */
public class PlayerDetailAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        // 1. 로그인 검증
        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int loginUserNum = AuthUtil.getLoginUserNum(request);

        if (loginUserNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        // 2. 대상 선수 번호 검증
        int targetUserNum = parsePositiveInt(request.getParameter("userNum"), 0);

        if (targetUserNum <= 0) {
            request.setAttribute("alertMsg", "올바르지 않은 선수 정보입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/player/find.do");
            return "common/alert.jsp";
        }

        PlayerDAO dao = PlayerDAO.getInstance();

        // 3. 선수 찾기 접근 가능 사용자 검증
        if (!dao.isPlayerFindAllowedUser(loginUserNum)) {
            request.setAttribute("alertMsg", "선수 상세 정보는 일반 회원과 클럽장만 이용할 수 있습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/dashboard.do");
            return "common/alert.jsp";
        }

        // 5. 선수 상세 조회
        PlayerDetailVO player = dao.getPlayerDetail(targetUserNum, loginUserNum);

        if (player == null) {
            request.setAttribute("alertMsg", "조회 가능한 선수를 찾을 수 없습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/player/find.do");
            return "common/alert.jsp";
        }

        // 6. JSP 전달
        request.setAttribute("player", player);
        request.setAttribute("targetUserNum", targetUserNum);
        request.setAttribute("loginUserNum", loginUserNum);

        return "user/player/detail.jsp";
    }

    /**
     * 양수 정수 파라미터 변환
     */
    private int parsePositiveInt(String value, int defaultValue) {
        try {
            int parsed = Integer.parseInt(value);

            if (parsed > 0) {
                return parsed;
            }

            return defaultValue;

        } catch (Exception e) {
            return defaultValue;
        }
    }
}