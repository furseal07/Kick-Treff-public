package kr.chat.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import kr.chat.dao.ChatDAO;
import kr.controller.Action;
import kr.util.AuthUtil;

/**
 * 1:1 채팅 시작 Action
 *
 * URL:
 * /user/chat/start.do?targetUserNum=상대회원번호
 *
 * 담당 기능:
 * - 로그인 검증
 * - 심판/관리자 채팅 차단
 * - 대상 회원 번호 검증
 * - 본인과 채팅 차단
 * - 대상 회원 상태 검증
 * - 기존 채팅방 재사용
 * - 기존 방 없으면 새 채팅방 생성
 * - 채팅방으로 redirect
 */
public class ChatStartAction implements Action {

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

        // 2. 대상 회원 번호 검증
        int targetUserNum = parsePositiveInt(request.getParameter("targetUserNum"), 0);

        if (targetUserNum <= 0) {
            request.setAttribute("alertMsg", "올바르지 않은 채팅 대상입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/player/find.do");
            return "common/alert.jsp";
        }

        // 3. 본인과 채팅 차단
        if (targetUserNum == loginUserNum) {
            request.setAttribute("alertMsg", "본인과는 채팅할 수 없습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/player/find.do");
            return "common/alert.jsp";
        }

        ChatDAO dao = ChatDAO.getInstance();

        // 4. 로그인 사용자 채팅 가능 여부 검증
        if (!dao.isChatAllowedUser(loginUserNum)) {
            request.setAttribute("alertMsg", "채팅은 일반 회원과 클럽장만 이용할 수 있습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/dashboard.do");
            return "common/alert.jsp";
        }

        // 5. 상대방 채팅 가능 여부 검증
        if (!dao.isChatTargetAvailable(targetUserNum)) {
            request.setAttribute("alertMsg", "대화할 수 없는 상대입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/player/find.do");
            return "common/alert.jsp";
        }

        // 6. 기존 채팅방 재사용 또는 새 채팅방 생성
        int chatroomNum = dao.getOrCreateDirectRoom(loginUserNum, targetUserNum);

        if (chatroomNum <= 0) {
            request.setAttribute("alertMsg", "채팅방을 생성할 수 없습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/player/find.do");
            return "common/alert.jsp";
        }

        // 7. 사이드바 채팅 뱃지 갱신
        HttpSession session = request.getSession(false);

        if (session != null) {
            session.setAttribute(
                    "unreadChatCount",
                    dao.getUnreadMessageCount(loginUserNum)
            );
        }

        // 8. 채팅방으로 이동
        return "redirect:/user/chat/list.do?chatroomNum=" + chatroomNum;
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