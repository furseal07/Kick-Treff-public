package kr.chat.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

import kr.chat.vo.ChatRoomListVO;
import kr.chat.vo.ChatSummaryVO;
import kr.chat.vo.ChatMessageVO;
import kr.util.DBUtil;

/**
 * 사용자 채팅 목록 DAO
 *
 * 사용 테이블:
 * - ZBOARD_CHATROOM : 채팅방
 * - ZBOARD_CHAT     : 채팅 메시지
 * - USERS           : 상대방 정보
 * - POST            : 관련 게시글 제목
 *
 * read_check 규칙:
 * - 1 = 읽지 않음
 * - 0 = 읽음
 *
 * unreadCount는 "상대방이 보낸 메시지 중 내가 아직 읽지 않은 메시지"만 집계한다.
 */
public class ChatDAO {

    private static final ChatDAO instance = new ChatDAO();

    public static ChatDAO getInstance() {
        return instance;
    }

    private ChatDAO() {}

    /**
     * 채팅 기능 접근 가능 여부 확인
     * - 로그인 사용자여야 함
     * - ACTIVE 상태여야 함
     * - 심판 계정은 채팅 제외
     */
    public boolean isChatAllowedUser(int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql = ""
                + "SELECT COUNT(*) "
                + "FROM users "
                + "WHERE user_num = ? "
                + "AND status = 1 "
                + "AND role NOT IN (3, 9)";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);

            rs = pstmt.executeQuery();

            return rs.next() && rs.getInt(1) > 0;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 채팅 목록 상단 요약 정보
     * - 전체 채팅방 수
     * - 읽지 않은 채팅방 수
     * - 전체 읽지 않은 메시지 수
     * - 가장 최근 대화 시각
     */
    public ChatSummaryVO getSummary(int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        ChatSummaryVO summary = new ChatSummaryVO();

        try {
            conn = DBUtil.getConnection();

            String sql = ""
                + "SELECT COUNT(*) AS total_room_count, "
                + "       NVL(SUM(CASE WHEN NVL(uc.unread_count, 0) > 0 THEN 1 ELSE 0 END), 0) AS unread_room_count, "
                + "       NVL(SUM(NVL(uc.unread_count, 0)), 0) AS unread_message_count, "
                + "       TO_CHAR(MAX(NVL(lm.chat_date, r.room_date)), 'MM/DD HH24:MI') AS latest_time_label "
                + "FROM ( "
                + "      SELECT cr.chatroom_num, "
                + "             cr.board_num, "
                + "             cr.writer_num, "
                + "             cr.reader_num, "
                + "             cr.room_date, "
                + "             CASE WHEN cr.writer_num = ? THEN cr.reader_num ELSE cr.writer_num END AS partner_num "
                + "      FROM zboard_chatroom cr "
                + "      WHERE cr.writer_num = ? OR cr.reader_num = ? "
                + ") r "
                + "JOIN users u ON u.user_num = r.partner_num "
                + "LEFT JOIN ( "
                + "      SELECT chatroom_num, chat_num, user_num, message, chat_date "
                + "      FROM ( "
                + "            SELECT zc.*, "
                + "                   ROW_NUMBER() OVER(PARTITION BY zc.chatroom_num ORDER BY zc.chat_date DESC, zc.chat_num DESC) rn "
                + "            FROM zboard_chat zc "
                + "      ) "
                + "      WHERE rn = 1 "
                + ") lm ON lm.chatroom_num = r.chatroom_num "
                + "LEFT JOIN ( "
                + "      SELECT chatroom_num, COUNT(*) AS unread_count "
                + "      FROM zboard_chat "
                + "      WHERE user_num <> ? "
                + "      AND read_check = 1 "
                + "      GROUP BY chatroom_num "
                + ") uc ON uc.chatroom_num = r.chatroom_num "
                + "WHERE u.role <> 3";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            pstmt.setInt(2, userNum);
            pstmt.setInt(3, userNum);
            pstmt.setInt(4, userNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                summary.setTotalRoomCount(rs.getInt("total_room_count"));
                summary.setUnreadRoomCount(rs.getInt("unread_room_count"));
                summary.setUnreadMessageCount(rs.getInt("unread_message_count"));

                String latestTimeLabel = rs.getString("latest_time_label");
                summary.setLatestTimeLabel(latestTimeLabel == null ? "없음" : latestTimeLabel);
            }

            return summary;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 사이드바/대시보드 뱃지용 전체 미읽음 메시지 수
     */
    public int getUnreadMessageCount(int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql = ""
                + "SELECT COUNT(*) "
                + "FROM zboard_chat zc "
                + "JOIN zboard_chatroom cr ON cr.chatroom_num = zc.chatroom_num "
                + "WHERE (cr.writer_num = ? OR cr.reader_num = ?) "
                + "AND zc.user_num <> ? "
                + "AND zc.read_check = 1";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            pstmt.setInt(2, userNum);
            pstmt.setInt(3, userNum);

            rs = pstmt.executeQuery();

            return rs.next() ? rs.getInt(1) : 0;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 채팅방 목록 총 개수
     *
     * unreadFilter:
     * - null 또는 "all"    : 전체
     * - "unread"          : 안 읽은 메시지가 있는 채팅방만
     *
     * keyword:
     * - 상대 닉네임
     * - 최근 메시지
     * - 관련 게시글 제목
     */
    public int getChatRoomCount(int userNum, String unreadFilter, String keyword) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();

            sql.append("SELECT COUNT(*) ");
            sql.append(buildRoomBaseSql());
            appendRoomWhere(sql, unreadFilter, keyword);

            pstmt = conn.prepareStatement(sql.toString());

            int index = bindRoomBaseParams(pstmt, 1, userNum);
            bindRoomWhereParams(pstmt, index, keyword);

            rs = pstmt.executeQuery();

            return rs.next() ? rs.getInt(1) : 0;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 채팅방 목록 조회
     *
     * sort:
     * - latest : 최근 메시지순
     * - unread : 미읽음 많은 순
     * - name   : 상대방 닉네임순
     *
     * startRow/endRow:
     * - PagingUtil에서 계산한 시작/끝 row
     * - 예: 1~20, 21~40
     */
    public List<ChatRoomListVO> getChatRoomList(
            int userNum,
            String unreadFilter,
            String keyword,
            String sort,
            int startRow,
            int endRow) throws Exception {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        List<ChatRoomListVO> list = new ArrayList<ChatRoomListVO>();

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();

            sql.append("SELECT * FROM ( ");
            sql.append("    SELECT inner_room.*, ROWNUM rnum FROM ( ");
            sql.append("        SELECT r.chatroom_num, ");
            sql.append("               r.board_num, ");
            sql.append("               CASE WHEN r.board_num IS NULL THEN '1:1 직접 채팅' ELSE NVL(p.title, '관련 게시글 없음') END AS board_title,");
            sql.append("               u.user_num AS partner_num, ");
            sql.append("               u.nickname AS partner_nickname, ");
            sql.append("               u.profile_image AS partner_profile_image, ");
            sql.append("               u.role AS partner_role, ");
            sql.append("               u.status AS partner_status, ");
            sql.append("               lm.chat_num AS last_chat_num, ");
            sql.append("               lm.user_num AS last_sender_num, ");
            sql.append("               lm.message AS last_message, ");
            sql.append("               lm.chat_date AS last_message_at, ");
            sql.append("               TO_CHAR(lm.chat_date, 'MM/DD HH24:MI') AS last_message_time_label, ");
            sql.append("               r.room_date, ");
            sql.append("               TO_CHAR(r.room_date, 'MM/DD HH24:MI') AS room_date_label, ");
            sql.append("               NVL(uc.unread_count, 0) AS unread_count, ");
            sql.append("               CASE WHEN lm.chat_num IS NULL THEN 0 ELSE 1 END AS has_message ");

            sql.append(buildRoomBaseSql());
            appendRoomWhere(sql, unreadFilter, keyword);
            sql.append(buildOrderBy(sort));

            sql.append("    ) inner_room ");
            sql.append("    WHERE ROWNUM <= ? ");
            sql.append(") ");
            sql.append("WHERE rnum >= ?");

            pstmt = conn.prepareStatement(sql.toString());

            int index = bindRoomBaseParams(pstmt, 1, userNum);
            index = bindRoomWhereParams(pstmt, index, keyword);

            pstmt.setInt(index++, endRow);
            pstmt.setInt(index, startRow);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                ChatRoomListVO room = mapRoom(rs);
                list.add(room);
            }

            return list;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 채팅방 목록 조회 공통 FROM/JOIN 구문
     */
    private String buildRoomBaseSql() {
        return ""
            + "FROM ( "
            + "      SELECT cr.chatroom_num, "
            + "             cr.board_num, "
            + "             cr.writer_num, "
            + "             cr.reader_num, "
            + "             cr.room_date, "
            + "             CASE WHEN cr.writer_num = ? THEN cr.reader_num ELSE cr.writer_num END AS partner_num "
            + "      FROM zboard_chatroom cr "
            + "      WHERE cr.writer_num = ? OR cr.reader_num = ? "
            + ") r "
            + "JOIN users u ON u.user_num = r.partner_num "
            + "LEFT JOIN post p ON p.board_num = r.board_num "
            + "LEFT JOIN ( "
            + "      SELECT chatroom_num, chat_num, user_num, message, chat_date "
            + "      FROM ( "
            + "            SELECT zc.*, "
            + "                   ROW_NUMBER() OVER(PARTITION BY zc.chatroom_num ORDER BY zc.chat_date DESC, zc.chat_num DESC) rn "
            + "            FROM zboard_chat zc "
            + "      ) "
            + "      WHERE rn = 1 "
            + ") lm ON lm.chatroom_num = r.chatroom_num "
            + "LEFT JOIN ( "
            + "      SELECT chatroom_num, COUNT(*) AS unread_count "
            + "      FROM zboard_chat "
            + "      WHERE user_num <> ? "
            + "      AND read_check = 1 "
            + "      GROUP BY chatroom_num "
            + ") uc ON uc.chatroom_num = r.chatroom_num ";
    }

    /**
     * 채팅방 목록 조회 공통 WHERE 구문
     */
    private void appendRoomWhere(StringBuilder sql, String unreadFilter, String keyword) {
        sql.append("WHERE u.role <> 3 ");

        if ("unread".equals(unreadFilter)) {
            sql.append("AND NVL(uc.unread_count, 0) > 0 ");
        }

        if (keyword != null && keyword.trim().length() > 0) {
            sql.append("AND ( ");
            sql.append("    LOWER(u.nickname) LIKE ? ");
            sql.append("    OR LOWER(NVL(lm.message, '')) LIKE ? ");
            sql.append("    OR LOWER(NVL(p.title, '')) LIKE ? ");
            sql.append(") ");
        }
    }

    /**
     * buildRoomBaseSql()에서 사용하는 기본 파라미터 바인딩
     */
    private int bindRoomBaseParams(PreparedStatement pstmt, int index, int userNum) throws Exception {
        pstmt.setInt(index++, userNum); // CASE WHEN cr.writer_num = 로그인 유저
        pstmt.setInt(index++, userNum); // cr.writer_num = 로그인 유저
        pstmt.setInt(index++, userNum); // cr.reader_num = 로그인 유저
        pstmt.setInt(index++, userNum); // unread 계산 시 zboard_chat.user_num <> 로그인 유저

        return index;
    }

    /**
     * 검색어 파라미터 바인딩
     */
    private int bindRoomWhereParams(PreparedStatement pstmt, int index, String keyword) throws Exception {
        if (keyword != null && keyword.trim().length() > 0) {
            String key = "%" + keyword.trim().toLowerCase() + "%";

            pstmt.setString(index++, key);
            pstmt.setString(index++, key);
            pstmt.setString(index++, key);
        }

        return index;
    }

    /**
     * 정렬 조건
     */
    private String buildOrderBy(String sort) {
        if ("unread".equals(sort)) {
            return ""
                + "ORDER BY NVL(uc.unread_count, 0) DESC, "
                + "         NVL(lm.chat_date, r.room_date) DESC, "
                + "         r.chatroom_num DESC ";
        }

        if ("name".equals(sort)) {
            return ""
                + "ORDER BY u.nickname ASC, "
                + "         r.chatroom_num DESC ";
        }

        return ""
            + "ORDER BY NVL(lm.chat_date, r.room_date) DESC, "
            + "         r.chatroom_num DESC ";
    }

    /**
     * ResultSet -> ChatRoomListVO 변환
     */
    private ChatRoomListVO mapRoom(ResultSet rs) throws Exception {
        ChatRoomListVO room = new ChatRoomListVO();

        room.setChatroomNum(rs.getInt("chatroom_num"));
        room.setBoardNum(rs.getInt("board_num"));
        room.setBoardTitle(rs.getString("board_title"));

        room.setPartnerNum(rs.getInt("partner_num"));
        room.setPartnerNickname(rs.getString("partner_nickname"));
        room.setPartnerProfileImage(rs.getString("partner_profile_image"));
        room.setPartnerRole(rs.getInt("partner_role"));
        room.setPartnerStatus(rs.getInt("partner_status"));

        room.setLastChatNum(rs.getInt("last_chat_num"));
        room.setLastSenderNum(rs.getInt("last_sender_num"));
        room.setLastMessage(rs.getString("last_message"));

        Timestamp lastMessageAt = rs.getTimestamp("last_message_at");
        room.setLastMessageAt(lastMessageAt);
        room.setLastMessageTimeLabel(rs.getString("last_message_time_label"));

        Timestamp roomDate = rs.getTimestamp("room_date");
        room.setRoomDate(roomDate);
        room.setRoomDateLabel(rs.getString("room_date_label"));

        room.setUnreadCount(rs.getInt("unread_count"));
        room.setHasMessage(rs.getInt("has_message") == 1);

        if (room.isHasMessage()) {
            room.setLastMessagePreview(makePreview(room.getLastMessage(), 30));
        } else {
            room.setLastMessagePreview("아직 메시지가 없습니다.");
        }

        return room;
    }
    
    /**
     * 채팅방 참여자 여부 확인
     *
     * 로그인 사용자가 해당 채팅방의 writer 또는 reader인지 확인한다.
     */
    public boolean isRoomParticipant(int chatroomNum, int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql = ""
                + "SELECT COUNT(*) "
                + "FROM zboard_chatroom "
                + "WHERE chatroom_num = ? "
                + "AND (writer_num = ? OR reader_num = ?)";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, chatroomNum);
            pstmt.setInt(2, userNum);
            pstmt.setInt(3, userNum);

            rs = pstmt.executeQuery();

            return rs.next() && rs.getInt(1) > 0;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }


    /**
     * 채팅방 단건 조회
     *
     * 채팅방 상단 헤더에서 사용할 상대방 정보와
     * 최근 메시지, 미읽음 수를 함께 조회한다.
     */
    public ChatRoomListVO getChatRoom(int chatroomNum, int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql = ""
                + "SELECT r.chatroom_num, "
                + "       r.board_num, "
                + "       CASE WHEN r.board_num IS NULL THEN '1:1 직접 채팅' ELSE NVL(p.title, '관련 게시글 없음') END AS board_title, "
                + "       u.user_num AS partner_num, "
                + "       u.nickname AS partner_nickname, "
                + "       u.profile_image AS partner_profile_image, "
                + "       u.role AS partner_role, "
                + "       u.status AS partner_status, "
                + "       lm.chat_num AS last_chat_num, "
                + "       lm.user_num AS last_sender_num, "
                + "       lm.message AS last_message, "
                + "       lm.chat_date AS last_message_at, "
                + "       TO_CHAR(lm.chat_date, 'MM/DD HH24:MI') AS last_message_time_label, "
                + "       r.room_date, "
                + "       TO_CHAR(r.room_date, 'MM/DD HH24:MI') AS room_date_label, "
                + "       NVL(uc.unread_count, 0) AS unread_count, "
                + "       CASE WHEN lm.chat_num IS NULL THEN 0 ELSE 1 END AS has_message "
                + "FROM ( "
                + "      SELECT cr.chatroom_num, "
                + "             cr.board_num, "
                + "             cr.writer_num, "
                + "             cr.reader_num, "
                + "             cr.room_date, "
                + "             CASE WHEN cr.writer_num = ? THEN cr.reader_num ELSE cr.writer_num END AS partner_num "
                + "      FROM zboard_chatroom cr "
                + "      WHERE cr.chatroom_num = ? "
                + "      AND (cr.writer_num = ? OR cr.reader_num = ?) "
                + ") r "
                + "JOIN users u ON u.user_num = r.partner_num "
                + "LEFT JOIN post p ON p.board_num = r.board_num "
                + "LEFT JOIN ( "
                + "      SELECT chatroom_num, chat_num, user_num, message, chat_date "
                + "      FROM ( "
                + "            SELECT zc.*, "
                + "                   ROW_NUMBER() OVER(PARTITION BY zc.chatroom_num ORDER BY zc.chat_date DESC, zc.chat_num DESC) rn "
                + "            FROM zboard_chat zc "
                + "      ) "
                + "      WHERE rn = 1 "
                + ") lm ON lm.chatroom_num = r.chatroom_num "
                + "LEFT JOIN ( "
                + "      SELECT chatroom_num, COUNT(*) AS unread_count "
                + "      FROM zboard_chat "
                + "      WHERE user_num <> ? "
                + "      AND read_check = 1 "
                + "      GROUP BY chatroom_num "
                + ") uc ON uc.chatroom_num = r.chatroom_num";

            pstmt = conn.prepareStatement(sql);

            int index = 1;

            pstmt.setInt(index++, userNum);
            pstmt.setInt(index++, chatroomNum);
            pstmt.setInt(index++, userNum);
            pstmt.setInt(index++, userNum);
            pstmt.setInt(index++, userNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return mapRoom(rs);
            }

            return null;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }


    /**
     * 채팅방 최근 메시지 조회
     *
     * 요구사항:
     * - 초기 로드 시 최근 50건
     * - 화면 출력은 오래된 순
     *
     * 처리 방식:
     * 1. 최신순으로 limit 건을 먼저 자른다.
     * 2. 바깥 쿼리에서 다시 오래된 순으로 정렬한다.
     */
    public List<ChatMessageVO> getRecentMessages(
            int chatroomNum,
            int loginUserNum,
            int limit) throws Exception {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        List<ChatMessageVO> list = new ArrayList<ChatMessageVO>();

        try {
            conn = DBUtil.getConnection();

            String sql = ""
                + "SELECT * "
                + "FROM ( "
                + "      SELECT inner_msg.*, ROWNUM rnum "
                + "      FROM ( "
                + "            SELECT zc.chat_num, "
                + "                   zc.chatroom_num, "
                + "                   zc.user_num AS sender_num, "
                + "                   u.nickname AS sender_nickname, "
                + "                   u.profile_image AS sender_profile_image, "
                + "                   zc.message, "
                + "                   zc.chat_date, "
                + "                   TO_CHAR(zc.chat_date, 'MM/DD HH24:MI') AS chat_time_label, "
                + "                   zc.read_check "
                + "            FROM zboard_chat zc "
                + "            JOIN users u ON u.user_num = zc.user_num "
                + "            WHERE zc.chatroom_num = ? "
                + "            ORDER BY zc.chat_date DESC, zc.chat_num DESC "
                + "      ) inner_msg "
                + "      WHERE ROWNUM <= ? "
                + ") "
                + "ORDER BY chat_date ASC, chat_num ASC";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, chatroomNum);
            pstmt.setInt(2, limit);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                ChatMessageVO message = new ChatMessageVO();

                message.setChatNum(rs.getInt("chat_num"));
                message.setChatroomNum(rs.getInt("chatroom_num"));
                message.setSenderNum(rs.getInt("sender_num"));
                message.setSenderNickname(rs.getString("sender_nickname"));
                message.setSenderProfileImage(rs.getString("sender_profile_image"));
                message.setMessage(rs.getString("message"));
                message.setChatDate(rs.getTimestamp("chat_date"));
                message.setChatTimeLabel(rs.getString("chat_time_label"));
                message.setReadCheck(rs.getInt("read_check"));

                message.setMine(rs.getInt("sender_num") == loginUserNum);

                list.add(message);
            }

            return list;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 특정 메시지 번호 이후의 새 메시지 조회
     *
     * 폴링용 메서드
     * - lastChatNum 이후 메시지만 조회
     * - chat_num 오름차순으로 반환
     * - 한 번에 최대 limit 건만 반환
     */
    public List<ChatMessageVO> getMessagesAfter(
            int chatroomNum,
            int loginUserNum,
            int lastChatNum,
            int limit) throws Exception {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        List<ChatMessageVO> list = new ArrayList<ChatMessageVO>();

        try {
            conn = DBUtil.getConnection();

            String sql = ""
                + "SELECT * "
                + "FROM ( "
                + "      SELECT zc.chat_num, "
                + "             zc.chatroom_num, "
                + "             zc.user_num AS sender_num, "
                + "             u.nickname AS sender_nickname, "
                + "             u.profile_image AS sender_profile_image, "
                + "             zc.message, "
                + "             zc.chat_date, "
                + "             TO_CHAR(zc.chat_date, 'MM/DD HH24:MI') AS chat_time_label, "
                + "             zc.read_check "
                + "      FROM zboard_chat zc "
                + "      JOIN users u ON u.user_num = zc.user_num "
                + "      WHERE zc.chatroom_num = ? "
                + "      AND zc.chat_num > ? "
                + "      ORDER BY zc.chat_num ASC "
                + ") "
                + "WHERE ROWNUM <= ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, chatroomNum);
            pstmt.setInt(2, lastChatNum);
            pstmt.setInt(3, limit);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                ChatMessageVO message = new ChatMessageVO();

                message.setChatNum(rs.getInt("chat_num"));
                message.setChatroomNum(rs.getInt("chatroom_num"));
                message.setSenderNum(rs.getInt("sender_num"));
                message.setSenderNickname(rs.getString("sender_nickname"));
                message.setSenderProfileImage(rs.getString("sender_profile_image"));
                message.setMessage(rs.getString("message"));
                message.setChatDate(rs.getTimestamp("chat_date"));
                message.setChatTimeLabel(rs.getString("chat_time_label"));
                message.setReadCheck(rs.getInt("read_check"));

                message.setMine(rs.getInt("sender_num") == loginUserNum);

                list.add(message);
            }

            return list;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 채팅방 진입 시 상대방이 보낸 미읽음 메시지를 읽음 처리한다.
     *
     * read_check:
     * - 1 = 읽지 않음
     * - 0 = 읽음
     */
    public int readPartnerMessages(int chatroomNum, int loginUserNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();

            String sql = ""
                + "UPDATE zboard_chat "
                + "SET read_check = 0 "
                + "WHERE chatroom_num = ? "
                + "AND user_num <> ? "
                + "AND read_check = 1";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, chatroomNum);
            pstmt.setInt(2, loginUserNum);

            return pstmt.executeUpdate();

        } finally {
            DBUtil.executeClose(null, pstmt, conn);
        }
    }

    /**
     * 채팅 메시지 등록
     *
     * read_check:
     * - 1 = 읽지 않음
     * - 0 = 읽음
     *
     * 내가 보낸 메시지는 상대방 기준으로 아직 읽지 않은 메시지이므로
     * INSERT 시 read_check = 1 로 저장한다.
     */
    public int insertMessage(int chatroomNum, int senderNum, String message) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();

            String sql = ""
                + "INSERT INTO zboard_chat ( "
                + "       chat_num, "
                + "       chatroom_num, "
                + "       user_num, "
                + "       message, "
                + "       chat_date, "
                + "       read_check "
                + ") VALUES ( "
                + "       zboard_chat_seq.NEXTVAL, "
                + "       ?, "
                + "       ?, "
                + "       ?, "
                + "       SYSDATE, "
                + "       1 "
                + ")";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, chatroomNum);
            pstmt.setInt(2, senderNum);
            pstmt.setString(3, message);

            return pstmt.executeUpdate();

        } finally {
            DBUtil.executeClose(null, pstmt, conn);
        }
    }
    
    /**
     * 채팅 대상 사용자 검증
     *
     * 허용:
     * - ACTIVE 상태
     * - 일반 회원 또는 클럽장 성격의 사용자
     *
     * 차단:
     * - 심판 role = 3
     * - 관리자 role = 9
     * - 정지/탈퇴 사용자
     */
    public boolean isChatTargetAvailable(int targetUserNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql = ""
                + "SELECT COUNT(*) "
                + "FROM users "
                + "WHERE user_num = ? "
                + "AND status = 1 "
                + "AND role NOT IN (3, 9)";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, targetUserNum);

            rs = pstmt.executeQuery();

            return rs.next() && rs.getInt(1) > 0;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }
    
    /**
     * 1:1 채팅방 조회 또는 생성
     *
     * 처리 흐름:
     * 1. loginUserNum과 targetUserNum 사이의 기존 채팅방 조회
     * 2. 기존 방이 있으면 해당 chatroom_num 반환
     * 3. 없으면 새 채팅방 생성 후 chatroom_num 반환
     *
     * 주의:
     * 현재 설계서 기준 ZBOARD_CHATROOM 컬럼명은 wirter_num 이다.
     * 실제 DB가 writer_num이면 SQL 문자열의 wirter_num을 writer_num으로 변경한다.
     */
    public int getOrCreateDirectRoom(int loginUserNum, int targetUserNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            // 1. 기존 채팅방 조회
            int existingRoomNum = findDirectRoom(conn, loginUserNum, targetUserNum);

            if (existingRoomNum > 0) {
                conn.commit();
                return existingRoomNum;
            }

            // 2. 새 채팅방 번호 발급
            int chatroomNum = getNextChatRoomNum(conn);

            // 3. 새 채팅방 생성
            String sql = ""
                + "INSERT INTO zboard_chatroom ( "
                + "       chatroom_num, "
                + "       board_num, "
                + "       writer_num, "
                + "       reader_num, "
                + "       room_date "
                + ") VALUES ( "
                + "       ?, "
                + "       NULL, "
                + "       ?, "
                + "       ?, "
                + "       SYSDATE "
                + ")";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, chatroomNum);
            pstmt.setInt(2, loginUserNum);
            pstmt.setInt(3, targetUserNum);

            pstmt.executeUpdate();

            conn.commit();

            return chatroomNum;

        } catch (Exception e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (Exception ex) {
                    // rollback 실패는 원래 예외 흐름을 방해하지 않는다.
                }
            }

            throw e;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 채팅방 내 마지막 메시지 번호 조회
     *
     * 다음 단계에서 폴링 또는 메시지 전송 후 위치 제어에 사용할 수 있다.
     */
    public int getLastChatNum(int chatroomNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql = ""
                + "SELECT NVL(MAX(chat_num), 0) "
                + "FROM zboard_chat "
                + "WHERE chatroom_num = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, chatroomNum);

            rs = pstmt.executeQuery();

            return rs.next() ? rs.getInt(1) : 0;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }
    

    /**
     * 최근 메시지 미리보기 생성
     * 요구사항 기준 최대 30자
     */
    private String makePreview(String message, int maxLength) {
        if (message == null || message.trim().length() == 0) {
            return "아직 메시지가 없습니다.";
        }

        String normalized = message.replaceAll("\\s+", " ").trim();

        if (normalized.length() <= maxLength) {
            return normalized;
        }

        return normalized.substring(0, maxLength) + "…";
    }
    
    /**
     * 두 사용자 사이의 기존 1:1 채팅방 조회
     *
     * 양방향 모두 같은 채팅방으로 본다.
     * - A가 wirter_num, B가 reader_num
     * - B가 wirter_num, A가 reader_num
     */
    private int findDirectRoom(Connection conn, int userNum1, int userNum2) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql = ""
                + "SELECT chatroom_num "
                + "FROM ( "
                + "      SELECT chatroom_num "
                + "      FROM zboard_chatroom "
                + "      WHERE (writer_num = ? AND reader_num = ?) "
                + "         OR (writer_num = ? AND reader_num = ?) "
                + "      ORDER BY room_date DESC, chatroom_num DESC "
                + ") "
                + "WHERE ROWNUM = 1";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum1);
            pstmt.setInt(2, userNum2);
            pstmt.setInt(3, userNum2);
            pstmt.setInt(4, userNum1);

            rs = pstmt.executeQuery();

            return rs.next() ? rs.getInt("chatroom_num") : 0;

        } finally {
            DBUtil.executeClose(rs, pstmt, null);
        }
    }
    
    
    //채팅한 상대방에게 알림보내기
    public void insertChatNotification(int partnerNum, String senderNickname, String message, long chatroomNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();

            String content = message.length() > 50
                    ? message.substring(0, 50) + "..."
                    : message;

            String sql = ""
            	    + "INSERT INTO notification ("
            	    + "    notification_num, user_num, title, content,"
            	    + "    notification_type, is_read, created_at, link_url"
            	    + ") VALUES ("
            	    + "    notification_seq.NEXTVAL, ?, ?, ?, 6, 0, SYSDATE, ?"
            	    + ")";

            	pstmt = conn.prepareStatement(sql); 
            	pstmt.setInt(1, partnerNum);
            	String title = senderNickname + "님의 새 메시지";
            	if (title.length() > 50) {
            	    title = senderNickname.substring(0, 50 - 8) + "님의 새 메시지";
            	}
            	pstmt.setString(2, title);
            	pstmt.setString(3, content);
            	pstmt.setString(4, "/user/chat/room.do?chatroomNum=" + chatroomNum);
            pstmt.executeUpdate();

        } finally {
            DBUtil.executeClose(null, pstmt, conn);
        }
    }


    /**
     * ZBOARD_CHATROOM 시퀀스 번호 발급
     */
    private int getNextChatRoomNum(Connection conn) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql = "SELECT zboard_chatroom_seq.NEXTVAL FROM dual";

            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt(1);
            }

            throw new IllegalStateException("채팅방 시퀀스 번호를 생성할 수 없습니다.");

        } finally {
            DBUtil.executeClose(rs, pstmt, null);
        }
    }
}