package kr.chat.action;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import kr.chat.dao.ChatDAO;
import kr.chat.vo.ChatRoomListVO;
import kr.chat.vo.ChatSummaryVO;
import kr.controller.Action;
import kr.util.AuthUtil;
import kr.chat.vo.ChatMessageVO;

/**
 * 사용자 채팅방 목록 화면 Action
 *
 * URL:
 * /user/chat/list.do
 *
 * 담당 기능:
 * - 로그인 검증
 * - 심판 계정 차단
 * - 채팅방 목록 조회
 * - 전체 / 안 읽음 필터
 * - 최근순 / 미읽음순 / 상대명순 정렬
 * - 키워드 검색
 * - 20건 페이징
 */
public class ChatListAction implements Action {

	private static final int ROW_COUNT = 20;
	private static final int PAGE_COUNT = 5;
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

        ChatDAO dao = ChatDAO.getInstance();

        // 2. 채팅 가능 사용자 검증
        // USERS.status = 1 이고 role != 3 인 사용자만 허용
        if (!dao.isChatAllowedUser(userNum)) {
            request.setAttribute("alertMsg", "채팅은 일반 회원과 클럽장만 이용할 수 있습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/dashboard.do");
            return "common/alert.jsp";
        }

        // 3. 요청 파라미터 정리
        String unread = normalizeUnread(request.getParameter("unread"));
        String sort = normalizeSort(request.getParameter("sort"));
        String keyword = trimToNull(request.getParameter("keyword"));

        // 기존 프로젝트가 pageNum을 많이 쓰고 있어서 pageNum 기준으로 처리
        int currentPage = parsePositiveInt(request.getParameter("pageNum"), 1);
        
     // 오른쪽 패널에 띄울 선택된 채팅방
        int selectedChatroomNum = parsePositiveInt(request.getParameter("chatroomNum"), 0);

        ChatRoomListVO selectedRoom = null;
        List<ChatMessageVO> messages = null;
        int lastChatNum = 0;
        boolean canSend = false;

        if (selectedChatroomNum > 0) {

            // 선택된 채팅방도 반드시 참여자 검증
            if (!dao.isRoomParticipant(selectedChatroomNum, userNum)) {
                request.setAttribute("alertMsg", "접근 권한이 없는 채팅방입니다.");
                request.setAttribute("redirectUrl", request.getContextPath() + "/user/chat/list.do");
                return "common/alert.jsp";
            }

            selectedRoom = dao.getChatRoom(selectedChatroomNum, userNum);

            if (selectedRoom == null) {
                request.setAttribute("alertMsg", "존재하지 않는 채팅방입니다.");
                request.setAttribute("redirectUrl", request.getContextPath() + "/user/chat/list.do");
                return "common/alert.jsp";
            }

            // 상대방이 정지/탈퇴면 조회만 허용, 전송은 제한
            canSend = selectedRoom.getPartnerStatus() == 1;

            // 목록 페이지 안에서 채팅방을 열었으므로 미읽음 처리
            dao.readPartnerMessages(selectedChatroomNum, userNum);

            // 최근 메시지 50건 조회
            messages = dao.getRecentMessages(
                    selectedChatroomNum,
                    userNum,
                    INITIAL_MESSAGE_LIMIT
            );

            if (messages != null && !messages.isEmpty()) {
                lastChatNum = messages.get(messages.size() - 1).getChatNum();
            } else {
                lastChatNum = dao.getLastChatNum(selectedChatroomNum);
            }
        }

        // 4. 전체 개수 조회
        int totalCount = dao.getChatRoomCount(userNum, unread, keyword);

        // 5. 전체 페이지 계산
        int totalPage = (int)Math.ceil(totalCount / (double)ROW_COUNT);

        if (totalPage < 1) {
            totalPage = 1;
        }

        if (currentPage > totalPage) {
            currentPage = totalPage;
        }

        // 6. Oracle ROWNUM 페이징 범위 계산
        int startRow = (currentPage - 1) * ROW_COUNT + 1;
        int endRow = currentPage * ROW_COUNT;

        // 7. 채팅방 목록 조회
        List<ChatRoomListVO> chatRooms = dao.getChatRoomList(
                userNum,
                unread,
                keyword,
                sort,
                startRow,
                endRow
        );

        // 8. 상단 요약 정보 조회
        ChatSummaryVO summary = dao.getSummary(userNum);

        // 9. 페이지 번호 블록 계산
        int startPage = ((currentPage - 1) / PAGE_COUNT) * PAGE_COUNT + 1;
        int endPage = startPage + PAGE_COUNT - 1;

        if (endPage > totalPage) {
            endPage = totalPage;
        }

        List<Integer> pageNumbers = new ArrayList<Integer>();

        for (int i = startPage; i <= endPage; i++) {
            pageNumbers.add(i);
        }

        // 10. 페이징 링크에 유지할 검색/필터 쿼리
        String queryBase = buildQueryBase(unread, sort, keyword);

        // 11. 사이드바/대시보드 뱃지용 미읽음 채팅 수 세션 갱신
        HttpSession session = request.getSession(false);

        if (session != null && summary != null) {
            session.setAttribute("unreadChatCount", summary.getUnreadMessageCount());
        }

        // 12. JSP 전달 데이터
        request.setAttribute("chatRooms", chatRooms);
        request.setAttribute("summary", summary);

        request.setAttribute("totalCount", totalCount);
        request.setAttribute("currentPage", currentPage);
        request.setAttribute("totalPage", totalPage);
        request.setAttribute("startPage", startPage);
        request.setAttribute("endPage", endPage);
        request.setAttribute("pageNumbers", pageNumbers);

        request.setAttribute("queryBase", queryBase);

        request.setAttribute("pUnread", unread);
        request.setAttribute("pSort", sort);
        request.setAttribute("pKeyword", keyword);

        request.setAttribute("loginUserNum", userNum);

        request.setAttribute("selectedChatroomNum", selectedChatroomNum);
        request.setAttribute("selectedRoom", selectedRoom);
        request.setAttribute("messages", messages);
        request.setAttribute("chatroomNum", selectedChatroomNum);
        request.setAttribute("lastChatNum", lastChatNum);
        request.setAttribute("canSend", canSend);

        return "user/chat/list.jsp";
    }

    /**
     * 안 읽음 필터 정리
     *
     * unread=unread 이면 안 읽음만 조회
     * 그 외에는 전체 조회
     */
    private String normalizeUnread(String value) {
        if ("unread".equals(value)) {
            return "unread";
        }

        return "";
    }

    /**
     * 정렬값 정리
     *
     * latest : 최근 메시지순
     * unread : 미읽음 많은 순
     * name   : 상대방 닉네임순
     */
    private String normalizeSort(String value) {
        if ("unread".equals(value)) {
            return "unread";
        }

        if ("name".equals(value)) {
            return "name";
        }

        return "latest";
    }

    /**
     * 공백 검색어는 null 처리
     */
    private String trimToNull(String value) {
        if (value == null) {
            return null;
        }

        String trimmed = value.trim();

        if (trimmed.length() == 0) {
            return null;
        }

        return trimmed;
    }

    /**
     * pageNum 파라미터 안전 변환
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
     * 페이징 링크에 붙일 공통 쿼리 문자열 생성
     *
     * 예:
     * sort=latest&unread=unread&keyword=강남
     */
    private String buildQueryBase(String unread, String sort, String keyword) {
        StringBuilder query = new StringBuilder();

        query.append("sort=").append(url(sort == null ? "latest" : sort));

        if (unread != null && unread.length() > 0) {
            query.append("&unread=").append(url(unread));
        }

        if (keyword != null && keyword.length() > 0) {
            query.append("&keyword=").append(url(keyword));
        }

        return query.toString();
    }

    /**
     * URL 인코딩
     */
    private String url(String value) {
        return URLEncoder.encode(value, StandardCharsets.UTF_8);
    }
}