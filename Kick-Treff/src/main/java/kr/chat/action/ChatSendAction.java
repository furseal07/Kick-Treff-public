package kr.chat.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import kr.chat.dao.ChatDAO;
import kr.chat.vo.ChatRoomListVO;
import kr.controller.Action;
import kr.util.AuthUtil;

/**
 * 채팅 메시지 전송 Action
 *
 * URL:
 * /user/chat/send.do
 *
 * 담당 기능:
 * - 로그인 검증
 * - 심판 계정 차단
 * - 채팅방 번호 검증
 * - 채팅방 참여자 검증
 * - 메시지 필수/길이 검증
 * - 상대방 상태 검증
 * - 메시지 INSERT
 * - 전송 후 채팅방으로 redirect
 */
public class ChatSendAction implements Action {

    private static final int MAX_MESSAGE_LENGTH = 1000;

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

        // 1. 로그인 검증
        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int userNum = AuthUtil.getLoginUserNum(request);

        if (userNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        // 2. 채팅방 번호 검증
        int chatroomNum = parsePositiveInt(request.getParameter("chatroomNum"), 0);

        if (chatroomNum <= 0) {
            request.setAttribute("alertMsg", "올바르지 않은 채팅방입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/chat/list.do");
            return "common/alert.jsp";
        }

        // 3. 메시지 검증
        String message = normalizeMessage(request.getParameter("message"));

        if (message.length() == 0) {
            request.setAttribute("alertMsg", "메시지를 입력해주세요.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/chat/list.do?chatroomNum=" + chatroomNum);
            return "common/alert.jsp";
        }

        if (message.length() > MAX_MESSAGE_LENGTH) {
            request.setAttribute("alertMsg", "메시지는 최대 1000자까지 입력할 수 있습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/chat/list.do?chatroomNum=" + chatroomNum);
            return "common/alert.jsp";
        }

        ChatDAO dao = ChatDAO.getInstance();

        // 4. 채팅 가능 사용자 검증
        // 일반 회원/클럽장만 가능, 심판 계정은 제외
        if (!dao.isChatAllowedUser(userNum)) {
            request.setAttribute("alertMsg", "채팅은 일반 회원과 클럽장만 이용할 수 있습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/dashboard.do");
            return "common/alert.jsp";
        }

        // 5. 채팅방 참여자 검증
        if (!dao.isRoomParticipant(chatroomNum, userNum)) {
            request.setAttribute("alertMsg", "접근 권한이 없는 채팅방입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/chat/list.do");
            return "common/alert.jsp";
        }

        // 6. 채팅방 및 상대방 정보 조회
        ChatRoomListVO room = dao.getChatRoom(chatroomNum, userNum);

        if (room == null) {
            request.setAttribute("alertMsg", "존재하지 않는 채팅방입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/chat/list.do");
            return "common/alert.jsp";
        }

        // 7. 상대방 상태 검증
        // USERS.status = 1 ACTIVE 기준
        if (room.getPartnerStatus() != 1) {
            request.setAttribute("alertMsg", "대화할 수 없는 상대입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/chat/list.do?chatroomNum=" + chatroomNum);
            return "common/alert.jsp";
        }

        // 8. 상대방이 심판이면 전송 차단
        // USERS.role = 3 REF 기준
        if (room.getPartnerRole() == 3) {
            request.setAttribute("alertMsg", "심판 계정과는 채팅할 수 없습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/chat/list.do");
            return "common/alert.jsp";
        }

        // 9. 메시지 저장
        dao.insertMessage(chatroomNum, userNum, message);
        
     // 추가: 상대방에게 채팅 알림 전송
        dao.insertChatNotification(room.getPartnerNum(), room.getPartnerNickname(), message, chatroomNum);

        // 10. 사이드바 채팅 뱃지 갱신
        HttpSession session = request.getSession(false);

        if (session != null) {
            session.setAttribute(
                    "unreadChatCount",
                    dao.getUnreadMessageCount(userNum)
            );
        }

        // 11. 전송 후 같은 채팅방으로 이동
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

    /**
     * 메시지 정규화
     *
     * 앞뒤 공백은 제거하되,
     * 사용자가 입력한 줄바꿈은 유지한다.
     */
    private String normalizeMessage(String value) {
        if (value == null) {
            return "";
        }

        return value.trim();
    }
}