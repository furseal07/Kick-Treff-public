package kr.team.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import kr.util.DBUtil;

public class ClubJoinRequestDAO {

    private static ClubJoinRequestDAO instance = new ClubJoinRequestDAO();

    public static ClubJoinRequestDAO getInstance() {
        return instance;
    }

    private ClubJoinRequestDAO() {}

    /*
     * club_join_requests.status
     * 1 = PENDING
     * 2 = APPROVED
     * 3 = REJECTED
     * 4 = CANCELED
     *
     * clubs.status
     * 1 = 모집중
     * 2 = 모집마감
     * 3 = 해체
     *
     * clubs_member.status
     * 1 = 정상
     * 2 = 탈퇴
     * 3 = 강퇴
     *
     * clubs_member.role
     * 1 = 일반 팀원
     * 2 = 팀장
     */

    public int getJoinRequestStatus(int userNum, int clubNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT status " +
                "  FROM ( " +
                "        SELECT status " +
                "          FROM club_join_requests " +
                "         WHERE user_num = ? " +
                "           AND club_num = ? " +
                "         ORDER BY requested_at DESC, request_id DESC " +
                "       ) " +
                " WHERE ROWNUM = 1";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            pstmt.setInt(2, clubNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt("status");
            }

            return 0;
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    public boolean hasPendingRequest(int userNum, int clubNum) throws Exception {
        Connection conn = null;

        try {
            conn = DBUtil.getConnection();
            return hasPendingRequest(conn, userNum, clubNum);
        } finally {
            DBUtil.executeClose(null, null, conn);
        }
    }

    /**
     * 가입 신청 처리.
     *
     * 검증:
     * 1. 로그인 사용자 무소속 여부
     * 2. 클럽 모집중 여부
     * 3. 해당 팀 PENDING 중복 신청 여부
     * 4. 해당 팀 강퇴 이력 여부
     *
     * 처리:
     * 1. club_join_requests INSERT status=1
     * 2. 팀장에게 notification INSERT
     */
    public void insertJoinRequest(int userNum, int clubNum, String requestMessage) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            // 1. 사용자가 이미 정상 소속팀이 있는지 확인
            if (getMyActiveClubNum(conn, userNum) > 0) {
                throw new IllegalStateException("ALREADY_HAS_CLUB");
            }

            // 2. 클럽 상태와 팀장 조회
            ClubInfo clubInfo = getClubInfo(conn, clubNum);

            if (clubInfo == null) {
                throw new IllegalStateException("CLUB_NOT_FOUND");
            }

            if (clubInfo.status == 3) {
                throw new IllegalStateException("CLUB_DISBANDED");
            }

            if (clubInfo.status != 1) {
                throw new IllegalStateException("CLUB_NOT_RECRUITING");
            }

            // 3. 같은 팀에 PENDING 신청 중복 방지
            if (hasPendingRequest(conn, userNum, clubNum)) {
                throw new IllegalStateException("ALREADY_PENDING");
            }

            // 4. 해당 팀 강퇴 이력 차단
            if (hasKickedHistory(conn, userNum, clubNum)) {
                throw new IllegalStateException("KICKED_HISTORY");
            }

            // 5. 신청 메시지 길이 보정
            if (requestMessage == null) {
                requestMessage = "";
            }

            requestMessage = requestMessage.trim();

            if (requestMessage.length() > 200) {
                throw new IllegalArgumentException("REQUEST_MESSAGE_TOO_LONG");
            }

            // 6. 가입 신청 INSERT
            String insertSql =
                "INSERT INTO club_join_requests ( " +
                "    request_id, user_num, club_num, status, requested_at, request_message " +
                ") VALUES ( " +
                "    club_join_requests_seq.NEXTVAL, ?, ?, 1, SYSDATE, ? " +
                ")";

            pstmt = conn.prepareStatement(insertSql);
            pstmt.setInt(1, userNum);
            pstmt.setInt(2, clubNum);
            pstmt.setString(3, requestMessage);

            pstmt.executeUpdate();

            close(pstmt);
            pstmt = null;

            // 7. 팀장 알림 INSERT
            insertNotification(
                conn,
                clubInfo.leaderUserNum,
                "팀 가입 신청",
                clubInfo.clubName + "에 새로운 가입 신청이 도착했습니다.",
                1
            );

            conn.commit();

        } catch (Exception e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (Exception ignored) {}
            }

            throw e;

        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                } catch (Exception ignored) {}
            }

            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    public void cancelPendingRequest(int userNum, int requestId) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "UPDATE club_join_requests " +
                "   SET status = 4, " +
                "       processed_at = SYSDATE " +
                " WHERE request_id = ? " +
                "   AND user_num = ? " +
                "   AND status = 1";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, requestId);
            pstmt.setInt(2, userNum);

            int count = pstmt.executeUpdate();

            if (count == 0) {
                throw new IllegalStateException("CANCEL_NOT_ALLOWED");
            }

        } finally {
            DBUtil.executeClose(null, pstmt, conn);
        }
    }

    private int getMyActiveClubNum(Connection conn, int userNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT cm.clubs_num " +
                "  FROM clubs_member cm " +
                "  JOIN clubs c ON c.club_num = cm.clubs_num " +
                " WHERE cm.user_num = ? " +
                "   AND cm.status = 1 " +
                "   AND c.status <> 3 " +
                "   AND ROWNUM = 1";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt("clubs_num");
            }

            return 0;
        } finally {
            close(rs);
            close(pstmt);
        }
    }

    private boolean hasPendingRequest(Connection conn, int userNum, int clubNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT COUNT(*) " +
                "  FROM club_join_requests " +
                " WHERE user_num = ? " +
                "   AND club_num = ? " +
                "   AND status = 1";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            pstmt.setInt(2, clubNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt(1) > 0;
            }

            return false;
        } finally {
            close(rs);
            close(pstmt);
        }
    }

    private boolean hasKickedHistory(Connection conn, int userNum, int clubNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT COUNT(*) " +
                "  FROM clubs_member " +
                " WHERE user_num = ? " +
                "   AND clubs_num = ? " +
                "   AND status = 3";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            pstmt.setInt(2, clubNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt(1) > 0;
            }

            return false;
        } finally {
            close(rs);
            close(pstmt);
        }
    }

    private ClubInfo getClubInfo(Connection conn, int clubNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT club_num, user_num, name, status " +
                "  FROM clubs " +
                " WHERE club_num = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, clubNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                ClubInfo info = new ClubInfo();

                info.clubNum = rs.getInt("club_num");
                info.leaderUserNum = rs.getInt("user_num");
                info.clubName = rs.getString("name");
                info.status = rs.getInt("status");

                return info;
            }

            return null;
        } finally {
            close(rs);
            close(pstmt);
        }
    }

    private void insertNotification(Connection conn, int userNum, String title, String content, int type) throws Exception {
        PreparedStatement pstmt = null;

        try {
            String sql =
                "INSERT INTO notification ( " +
                "    notification_num, user_num, title, content, notification_type, is_read, created_at " +
                ") VALUES ( " +
                "    notification_seq.NEXTVAL, ?, ?, ?, ?, 0, SYSDATE " +
                ")";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            pstmt.setString(2, title);
            pstmt.setString(3, content);
            pstmt.setInt(4, type);

            pstmt.executeUpdate();

        } finally {
            close(pstmt);
        }
    }

    private void close(AutoCloseable ac) {
        if (ac != null) {
            try {
                ac.close();
            } catch (Exception ignored) {}
        }
    }

    private static class ClubInfo {
        int clubNum;
        int leaderUserNum;
        String clubName;
        int status;
    }
}