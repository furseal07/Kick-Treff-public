package kr.chat.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import kr.chat.dao.ChatDAO;
import kr.chat.vo.ChatMessageVO;
import kr.chat.vo.ChatRoomListVO;
import kr.controller.Action;
import kr.util.AuthUtil;

/**
 * 채팅방 메시지 화면 Action
 *
 * URL:
 * /user/chat/room.do?chatroomNum=1
 *
 * 담당 기능:
 * - 로그인 검증
 * - 심판 계정 차단
 * - 채팅방 참여자 검증
 * - 채팅방 상대 정보 조회
 * - 최근 메시지 50건 조회
 * - 채팅방 진입 시 상대 메시지 읽음 처리
 */
public class ChatRoomAction implements Action {

    private static final int INITIAL_MESSAGE_LIMIT = 50;

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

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

        ChatDAO dao = ChatDAO.getInstance();

        // 3. 채팅 가능 사용자 검증
        // 일반 회원/클럽장만 채팅 가능, 심판 계정은 제외
        if (!dao.isChatAllowedUser(userNum)) {
            request.setAttribute("alertMsg", "채팅은 일반 회원과 클럽장만 이용할 수 있습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/dashboard.do");
            return "common/alert.jsp";
        }

        // 4. 채팅방 참여자 검증
        if (!dao.isRoomParticipant(chatroomNum, userNum)) {
            request.setAttribute("alertMsg", "접근 권한이 없는 채팅방입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/chat/list.do");
            return "common/alert.jsp";
        }

        // 5. 채팅방 정보 조회
        ChatRoomListVO room = dao.getChatRoom(chatroomNum, userNum);

        if (room == null) {
            request.setAttribute("alertMsg", "존재하지 않는 채팅방입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/chat/list.do");
            return "common/alert.jsp";
        }

        // 6. 상대방이 탈퇴 또는 정지 상태면 전송은 제한한다.
        // 조회 자체는 가능하게 둔다.
        boolean canSend = room.getPartnerStatus() == 1;

        // 7. 채팅방 진입 시 상대방이 보낸 미읽음 메시지를 읽음 처리
        dao.readPartnerMessages(chatroomNum, userNum);

        // 8. 최근 메시지 50건 조회
        List<ChatMessageVO> messages = dao.getRecentMessages(
                chatroomNum,
                userNum,
                INITIAL_MESSAGE_LIMIT
        );

        // 9. 마지막 메시지 번호
        int lastChatNum = 0;

        if (messages != null && !messages.isEmpty()) {
            lastChatNum = messages.get(messages.size() - 1).getChatNum();
        } else {
            lastChatNum = dao.getLastChatNum(chatroomNum);
        }

        // 10. 사이드바 채팅 뱃지 갱신
        HttpSession session = request.getSession(false);

        if (session != null) {
            session.setAttribute(
                    "unreadChatCount",
                    dao.getUnreadMessageCount(userNum)
            );
        }

        // 11. JSP 전달 데이터
        request.setAttribute("room", room);
        request.setAttribute("messages", messages);
        request.setAttribute("loginUserNum", userNum);
        request.setAttribute("chatroomNum", chatroomNum);
        request.setAttribute("lastChatNum", lastChatNum);
        request.setAttribute("canSend", canSend);

        return "user/chat/room.jsp";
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