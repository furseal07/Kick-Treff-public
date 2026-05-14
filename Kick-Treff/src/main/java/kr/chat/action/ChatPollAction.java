package kr.chat.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import kr.chat.dao.ChatDAO;
import kr.chat.vo.ChatMessageVO;
import kr.controller.Action;
import kr.util.AuthUtil;

/**
 * 채팅방 새 메시지 폴링 Action
 *
 * URL:
 * /user/chat/poll.do?chatroomNum=1&lastChatNum=10
 *
 * 응답:
 * common/ajax_view.jsp 를 통해 JSON 문자열 출력
 */
public class ChatPollAction implements Action {

    private static final int POLL_LIMIT = 30;

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

        // ajax_view.jsp는 text/plain이지만 fetch().json()으로 파싱 가능
        response.setCharacterEncoding("UTF-8");

        // 1. 로그인 검증
        if (!AuthUtil.isLogin(request)) {
            return json(request, "{\"result\":\"error\",\"message\":\"로그인이 필요합니다.\"}");
        }

        int userNum = AuthUtil.getLoginUserNum(request);

        if (userNum <= 0) {
            return json(request, "{\"result\":\"error\",\"message\":\"로그인이 필요합니다.\"}");
        }

        // 2. 파라미터 검증
        int chatroomNum = parsePositiveInt(request.getParameter("chatroomNum"), 0);
        int lastChatNum = parseNonNegativeInt(request.getParameter("lastChatNum"), 0);

        if (chatroomNum <= 0) {
            return json(request, "{\"result\":\"error\",\"message\":\"올바르지 않은 채팅방입니다.\"}");
        }

        ChatDAO dao = ChatDAO.getInstance();

        // 3. 채팅 가능 사용자 검증
        if (!dao.isChatAllowedUser(userNum)) {
            return json(request, "{\"result\":\"error\",\"message\":\"채팅 권한이 없습니다.\"}");
        }

        // 4. 채팅방 참여자 검증
        if (!dao.isRoomParticipant(chatroomNum, userNum)) {
            return json(request, "{\"result\":\"error\",\"message\":\"접근 권한이 없는 채팅방입니다.\"}");
        }

        // 5. 새 메시지 조회
        List<ChatMessageVO> messages = dao.getMessagesAfter(
                chatroomNum,
                userNum,
                lastChatNum,
                POLL_LIMIT
        );

        int newestChatNum = lastChatNum;

        if (messages != null && !messages.isEmpty()) {
            newestChatNum = messages.get(messages.size() - 1).getChatNum();
        }

        // 6. 현재 사용자가 채팅방을 보고 있으므로 상대방 메시지는 읽음 처리
        dao.readPartnerMessages(chatroomNum, userNum);

        // 7. 사이드바 미읽음 메시지 수 갱신
        int unreadChatCount = dao.getUnreadMessageCount(userNum);

        HttpSession session = request.getSession(false);

        if (session != null) {
            session.setAttribute("unreadChatCount", unreadChatCount);
        }

        // 8. JSON 생성
        StringBuilder json = new StringBuilder();

        json.append("{");
        json.append("\"result\":\"success\",");
        json.append("\"lastChatNum\":").append(newestChatNum).append(",");
        json.append("\"unreadChatCount\":").append(unreadChatCount).append(",");
        json.append("\"messages\":[");

        if (messages != null) {
            for (int i = 0; i < messages.size(); i++) {
                ChatMessageVO msg = messages.get(i);

                if (i > 0) {
                    json.append(",");
                }

                json.append("{");
                json.append("\"chatNum\":").append(msg.getChatNum()).append(",");
                json.append("\"chatroomNum\":").append(msg.getChatroomNum()).append(",");
                json.append("\"senderNum\":").append(msg.getSenderNum()).append(",");
                json.append("\"senderNickname\":\"").append(escapeJson(msg.getSenderNickname())).append("\",");
                json.append("\"senderInitial\":\"").append(escapeJson(msg.getSenderInitial())).append("\",");
                json.append("\"senderProfileImage\":\"").append(escapeJson(msg.getSenderProfileImage())).append("\",");
                json.append("\"message\":\"").append(escapeJson(msg.getMessage())).append("\",");
                json.append("\"chatTimeLabel\":\"").append(escapeJson(msg.getChatTimeLabel())).append("\",");
                json.append("\"readCheck\":").append(msg.getReadCheck()).append(",");
                json.append("\"mine\":").append(msg.isMine());
                json.append("}");
            }
        }

        json.append("]");
        json.append("}");

        return json(request, json.toString());
    }

    /**
     * ajax_view.jsp로 JSON 문자열 전달
     */
    private String json(HttpServletRequest request, String json) {
        request.setAttribute("ajaxData", json);
        return "common/ajax_view.jsp";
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
     * 0 이상 정수 파라미터 변환
     */
    private int parseNonNegativeInt(String value, int defaultValue) {
        try {
            int parsed = Integer.parseInt(value);

            if (parsed >= 0) {
                return parsed;
            }

            return defaultValue;

        } catch (Exception e) {
            return defaultValue;
        }
    }

    /**
     * JSON 문자열 이스케이프
     *
     * 외부 JSON 라이브러리 없이 안전하게 문자열을 내려주기 위한 처리
     */
    private String escapeJson(String value) {
        if (value == null) {
            return "";
        }

        StringBuilder sb = new StringBuilder();

        for (int i = 0; i < value.length(); i++) {
            char ch = value.charAt(i);

            switch (ch) {
                case '"':
                    sb.append("\\\"");
                    break;
                case '\\':
                    sb.append("\\\\");
                    break;
                case '\b':
                    sb.append("\\b");
                    break;
                case '\f':
                    sb.append("\\f");
                    break;
                case '\n':
                    sb.append("\\n");
                    break;
                case '\r':
                    sb.append("\\r");
                    break;
                case '\t':
                    sb.append("\\t");
                    break;
                default:
                    if (ch < 32) {
                        sb.append(String.format("\\u%04x", (int)ch));
                    } else {
                        sb.append(ch);
                    }
                    break;
            }
        }

        return sb.toString();
    }
}