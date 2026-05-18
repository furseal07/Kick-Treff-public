package kr.admin.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.mindrot.jbcrypt.BCrypt;

import kr.admin.vo.AdminRefereeAccountVO;
import kr.util.DBUtil;

/**
 * 관리자 심판 계정 관리 DAO
 */
public class AdminRefereeAccountDAO {

    private static final AdminRefereeAccountDAO instance = new AdminRefereeAccountDAO();

    public static AdminRefereeAccountDAO getInstance() {
        return instance;
    }

    private AdminRefereeAccountDAO() {}

    public int getRefereeCount(String status, String keyword) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;
        int index = 0;

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();
            sql.append("SELECT COUNT(*) FROM users u WHERE u.role = 3 ");
            appendCondition(sql, status, keyword);

            pstmt = conn.prepareStatement(sql.toString());
            index = bindCondition(pstmt, index, status, keyword);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                count = rs.getInt(1);
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return count;
    }

    public List<AdminRefereeAccountVO> getRefereeList(int start, int end,
                                                       String status,
                                                       String keyword,
                                                       String sort) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<AdminRefereeAccountVO> list = new ArrayList<>();
        int index = 0;

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();

            sql.append("SELECT * FROM ( ");
            sql.append("  SELECT a.*, ROWNUM rnum FROM ( ");
            sql.append("    SELECT ");
            sql.append(buildSelectColumns());
            sql.append("      FROM users u ");
            sql.append("     WHERE u.role = 3 ");

            appendCondition(sql, status, keyword);
            sql.append(getOrderSql(sort));

            sql.append("  ) a ");
            sql.append(") WHERE rnum >= ? AND rnum <= ? ");

            pstmt = conn.prepareStatement(sql.toString());

            index = bindCondition(pstmt, index, status, keyword);
            pstmt.setInt(++index, start);
            pstmt.setInt(++index, end);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                list.add(mapReferee(rs));
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return list;
    }

    public int getStatusCount(int status) throws Exception {
        return selectInt("SELECT COUNT(*) FROM users WHERE role = 3 AND status = ?", status);
    }

    public int getUnassignedRefereeCount() throws Exception {
        return selectInt(
                "SELECT COUNT(*) FROM users u " +
                " WHERE u.role = 3 " +
                "   AND u.status = 1 " +
                "   AND NOT EXISTS (SELECT 1 FROM stadiums s WHERE s.user_num = u.user_num AND s.status <> 3)",
                0
        );
    }

    public List<Map<String, Object>> getStadiumOptions() throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Map<String, Object>> list = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT s.stadium_num, s.name, s.address, s.status, " +
                "       NVL(s.user_num, 0) AS ref_user_num, " +
                "       u.nickname AS ref_nickname " +
                "  FROM stadiums s " +
                "  LEFT JOIN users u ON s.user_num = u.user_num " +
                " WHERE s.status <> 3 " +
                " ORDER BY s.status ASC, s.name ASC";

            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Map<String, Object> m = new HashMap<>();
                m.put("stadiumNum", rs.getLong("stadium_num"));
                m.put("name", rs.getString("name"));
                m.put("address", rs.getString("address"));
                m.put("status", rs.getInt("status"));
                m.put("refUserNum", rs.getLong("ref_user_num"));
                m.put("refNickname", rs.getString("ref_nickname"));
                list.add(m);
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return list;
    }

    public long insertReferee(AdminRefereeAccountVO referee, long stadiumNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        long userNum = 0;

        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            if (existsLoginId(conn, referee.getLoginId(), 0)) {
                throw new IllegalStateException("DUPLICATED_LOGIN_ID");
            }

            if (existsNickname(conn, referee.getNickname(), 0)) {
                throw new IllegalStateException("DUPLICATED_NICKNAME");
            }

            if (existsEmail(conn, referee.getEmail(), 0)) {
                throw new IllegalStateException("DUPLICATED_EMAIL");
            }

            String seqSql = "SELECT users_seq.NEXTVAL FROM dual";
            pstmt = conn.prepareStatement(seqSql);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                userNum = rs.getLong(1);
            }

            close(rs);
            close(pstmt);
            rs = null;
            pstmt = null;

            String insertSql =
                "INSERT INTO users ( " +
                "    user_num, login_id, passwd, name, nickname, email, phone, " +
                "    gender, birth_date, zipcode, address_basic, address_detail, " +
                "    profile_image, role, status, tier_score, point_balance, created_at " +
                ") VALUES ( " +
                "    ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 3, 1, 0, 0, SYSDATE " +
                ")";

            pstmt = conn.prepareStatement(insertSql);
            pstmt.setLong(1, userNum);
            pstmt.setString(2, referee.getLoginId());
            pstmt.setString(3, referee.getPasswd());
            pstmt.setString(4, referee.getName());
            pstmt.setString(5, referee.getNickname());
            pstmt.setString(6, referee.getEmail());
            pstmt.setString(7, referee.getPhone());
            pstmt.setInt(8, referee.getGender());
            pstmt.setDate(9, referee.getBirthDate());
            pstmt.setString(10, referee.getDisplayZipcode());
            pstmt.setString(11, referee.getDisplayAddressBasic());
            pstmt.setString(12, referee.getAddressDetail());
            pstmt.setString(13, referee.getDisplayProfileImage());

            pstmt.executeUpdate();

            close(pstmt);
            pstmt = null;

            if (stadiumNum > 0) {
                assignStadiumToReferee(conn, stadiumNum, userNum);
            }

            insertNotification(
                    conn,
                    userNum,
                    "심판 계정 생성",
                    "KICK-TREFF 심판 계정이 생성되었습니다. 첫 로그인 후 비밀번호 변경을 권장합니다."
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

        return userNum;
    }

    /**
     * 심판 상태 변경.
     *
     * ACTIVE:
     * - SUSPENDED 상태 복구만 허용
     *
     * SUSPENDED:
     * - 로그인 차단
     * - 구장 배정 관계 유지
     * - 단, 모집/확정 미래 경기가 있으면 차단
     *
     * DELETED:
     * - Soft Delete
     * - 개인정보 마스킹
     * - 구장 배정 관계 제거
     * - 단, 모집/확정 미래 경기가 있으면 차단
     */
    public void updateRefereeStatus(long refereeUserNum, int newStatus, String reason) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            int currentStatus = 0;

            String selectSql =
                "SELECT status " +
                "  FROM users " +
                " WHERE user_num = ? " +
                "   AND role = 3 " +
                " FOR UPDATE";

            pstmt = conn.prepareStatement(selectSql);
            pstmt.setLong(1, refereeUserNum);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                currentStatus = rs.getInt("status");
            } else {
                throw new IllegalStateException("NOT_FOUND");
            }

            close(rs);
            close(pstmt);
            rs = null;
            pstmt = null;

            if (currentStatus == 3 && newStatus != 3) {
                throw new IllegalStateException("CANNOT_RESTORE_DELETED");
            }

            if ((newStatus == 2 || newStatus == 3) && countActiveFutureMatches(conn, refereeUserNum) > 0) {
                throw new IllegalStateException("ACTIVE_MATCH_EXISTS");
            }

            if (newStatus == 1) {
                String sql =
                    "UPDATE users " +
                    "   SET status = 1, suspended_until = NULL, updated_at = SYSDATE " +
                    " WHERE user_num = ? AND role = 3";

                pstmt = conn.prepareStatement(sql);
                pstmt.setLong(1, refereeUserNum);
                pstmt.executeUpdate();

                close(pstmt);
                pstmt = null;

                insertNotification(
                        conn,
                        refereeUserNum,
                        "계정 활성화",
                        "관리자에 의해 심판 계정이 ACTIVE 상태로 복구되었습니다. 사유: " + reason
                );

            } else if (newStatus == 2) {
                String sql =
                    "UPDATE users " +
                    "   SET status = 2, " +
                    "       suspended_until = TO_DATE('9999-12-31', 'YYYY-MM-DD'), " +
                    "       updated_at = SYSDATE " +
                    " WHERE user_num = ? AND role = 3";

                pstmt = conn.prepareStatement(sql);
                pstmt.setLong(1, refereeUserNum);
                pstmt.executeUpdate();

                close(pstmt);
                pstmt = null;

                insertNotification(
                        conn,
                        refereeUserNum,
                        "심판 계정 정지",
                        "관리자에 의해 심판 계정이 SUSPENDED 상태로 변경되었습니다. 사유: " + reason
                );

            } else if (newStatus == 3) {
                String maskedNickname = "삭제심판_" + refereeUserNum;
                String maskedEmail = "deleted_ref_" + refereeUserNum + "@deleted.local";
                String randomPasswordHash = BCrypt.hashpw("deleted-" + refereeUserNum + "-" + System.nanoTime(), BCrypt.gensalt());

                String sql =
                    "UPDATE users " +
                    "   SET status = 3, " +
                    "       login_id = login_id, " +
                    "       passwd = ?, " +
                    "       name = '삭제심판', " +
                    "       nickname = ?, " +
                    "       email = ?, " +
                    "       phone = '000-0000-0000', " +
                    "       zipcode = '00000', " +
                    "       address_basic = '삭제 처리', " +
                    "       address_detail = '삭제 처리', " +
                    "       profile_image = NULL, " +
                    "       suspended_until = NULL, " +
                    "       updated_at = SYSDATE " +
                    " WHERE user_num = ? AND role = 3";

                pstmt = conn.prepareStatement(sql);
                pstmt.setString(1, randomPasswordHash);
                pstmt.setString(2, maskedNickname);
                pstmt.setString(3, maskedEmail);
                pstmt.setLong(4, refereeUserNum);
                pstmt.executeUpdate();

                close(pstmt);
                pstmt = null;

                removeRefereeAssignments(conn, refereeUserNum);

            } else {
                throw new IllegalArgumentException("INVALID_STATUS");
            }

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

    private String buildSelectColumns() {
        return ""
            + "u.user_num, u.login_id, u.name, u.nickname, u.email, u.phone, "
            + "u.gender, u.birth_date, u.zipcode, u.address_basic, u.address_detail, "
            + "u.profile_image, u.status, u.suspended_until, u.last_login_at, u.created_at, u.updated_at, "
            + "(SELECT COUNT(*) FROM stadiums s WHERE s.user_num = u.user_num AND s.status <> 3) AS assigned_stadium_count, "
            + "(SELECT LISTAGG(s.name, ', ') WITHIN GROUP (ORDER BY s.name) "
            + "   FROM stadiums s WHERE s.user_num = u.user_num AND s.status <> 3) AS assigned_stadium_names, "
            + "(" + activeFutureMatchCountSql("u.user_num") + ") AS active_future_match_count, "
            + "(SELECT COUNT(*) FROM match_results mr WHERE mr.recorded_by = u.user_num) AS completed_record_count, "
            + "(" + pendingRecordCountSql("u.user_num") + ") AS pending_record_count ";
    }

    private void appendCondition(StringBuilder sql, String status, String keyword) {
        if (status != null && status.length() > 0) {
            sql.append(" AND u.status = ? ");
        }

        if (keyword != null && keyword.trim().length() > 0) {
            sql.append(" AND (u.login_id LIKE '%' || ? || '%' ");
            sql.append("      OR u.nickname LIKE '%' || ? || '%' ");
            sql.append("      OR u.name LIKE '%' || ? || '%' ");
            sql.append("      OR u.email LIKE '%' || ? || '%') ");
        }
    }

    private int bindCondition(PreparedStatement pstmt, int index, String status, String keyword) throws Exception {
        if (status != null && status.length() > 0) {
            pstmt.setInt(++index, Integer.parseInt(status));
        }

        if (keyword != null && keyword.trim().length() > 0) {
            String value = keyword.trim();
            pstmt.setString(++index, value);
            pstmt.setString(++index, value);
            pstmt.setString(++index, value);
            pstmt.setString(++index, value);
        }

        return index;
    }

    private String getOrderSql(String sort) {
        if ("login".equals(sort)) {
            return " ORDER BY u.last_login_at DESC NULLS LAST, u.user_num DESC ";
        }

        if ("nickname".equals(sort)) {
            return " ORDER BY u.nickname ASC, u.user_num DESC ";
        }

        if ("status".equals(sort)) {
            return " ORDER BY u.status ASC, u.user_num DESC ";
        }

        return " ORDER BY u.created_at DESC, u.user_num DESC ";
    }

    private AdminRefereeAccountVO mapReferee(ResultSet rs) throws Exception {
        AdminRefereeAccountVO vo = new AdminRefereeAccountVO();

        vo.setUserNum(rs.getLong("user_num"));
        vo.setLoginId(rs.getString("login_id"));
        vo.setName(rs.getString("name"));
        vo.setNickname(rs.getString("nickname"));
        vo.setEmail(rs.getString("email"));
        vo.setPhone(rs.getString("phone"));
        vo.setGender(rs.getInt("gender"));
        vo.setBirthDate(rs.getDate("birth_date"));
        vo.setZipcode(rs.getString("zipcode"));
        vo.setAddressBasic(rs.getString("address_basic"));
        vo.setAddressDetail(rs.getString("address_detail"));
        vo.setProfileImage(rs.getString("profile_image"));
        vo.setStatus(rs.getInt("status"));
        vo.setSuspendedUntil(rs.getDate("suspended_until"));
        vo.setLastLoginAt(rs.getDate("last_login_at"));
        vo.setCreatedAt(rs.getDate("created_at"));
        vo.setUpdatedAt(rs.getDate("updated_at"));

        vo.setAssignedStadiumCount(rs.getInt("assigned_stadium_count"));
        vo.setAssignedStadiumNames(rs.getString("assigned_stadium_names"));
        vo.setActiveFutureMatchCount(rs.getInt("active_future_match_count"));
        vo.setCompletedRecordCount(rs.getInt("completed_record_count"));
        vo.setPendingRecordCount(rs.getInt("pending_record_count"));

        return vo;
    }

    private boolean existsLoginId(Connection conn, String loginId, long excludeUserNum) throws Exception {
        return exists(conn, "SELECT COUNT(*) FROM users WHERE login_id = ? AND user_num <> ?", loginId, excludeUserNum);
    }

    private boolean existsNickname(Connection conn, String nickname, long excludeUserNum) throws Exception {
        return exists(conn, "SELECT COUNT(*) FROM users WHERE nickname = ? AND user_num <> ?", nickname, excludeUserNum);
    }

    private boolean existsEmail(Connection conn, String email, long excludeUserNum) throws Exception {
        return exists(conn, "SELECT COUNT(*) FROM users WHERE email = ? AND user_num <> ?", email, excludeUserNum);
    }

    private boolean exists(Connection conn, String sql, String value, long excludeUserNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, value);
            pstmt.setLong(2, excludeUserNum);

            rs = pstmt.executeQuery();

            return rs.next() && rs.getInt(1) > 0;

        } finally {
            close(rs);
            close(pstmt);
        }
    }

    private void assignStadiumToReferee(Connection conn, long stadiumNum, long refereeUserNum) throws Exception {
        PreparedStatement pstmt = null;

        try {
            String updateStadiumSql =
                "UPDATE stadiums " +
                "   SET user_num = ? " +
                " WHERE stadium_num = ? " +
                "   AND status <> 3";

            pstmt = conn.prepareStatement(updateStadiumSql);
            pstmt.setLong(1, refereeUserNum);
            pstmt.setLong(2, stadiumNum);
            pstmt.executeUpdate();

            close(pstmt);
            pstmt = null;

            String updateReservationSql =
                "UPDATE stadium_reservations " +
                "   SET ref_num = ? " +
                " WHERE stadium_num = ? " +
                "   AND TRUNC(res_date) >= TRUNC(SYSDATE) " +
                "   AND status = 1";

            pstmt = conn.prepareStatement(updateReservationSql);
            pstmt.setLong(1, refereeUserNum);
            pstmt.setLong(2, stadiumNum);
            pstmt.executeUpdate();

            close(pstmt);
            pstmt = null;

            String updateMatchSql =
                "UPDATE matches m " +
                "   SET m.ref_num = ? " +
                " WHERE m.status IN (1, 2) " +
                "   AND EXISTS ( " +
                "       SELECT 1 " +
                "         FROM stadium_reservations sr " +
                "        WHERE sr.res_num = m.res_num " +
                "          AND sr.stadium_num = ? " +
                "          AND TRUNC(sr.res_date) >= TRUNC(SYSDATE) " +
                "   )";

            pstmt = conn.prepareStatement(updateMatchSql);
            pstmt.setLong(1, refereeUserNum);
            pstmt.setLong(2, stadiumNum);
            pstmt.executeUpdate();

        } finally {
            close(pstmt);
        }
    }

    private void removeRefereeAssignments(Connection conn, long refereeUserNum) throws Exception {
        PreparedStatement pstmt = null;

        try {
            String stadiumSql =
                "UPDATE stadiums " +
                "   SET user_num = NULL " +
                " WHERE user_num = ?";

            pstmt = conn.prepareStatement(stadiumSql);
            pstmt.setLong(1, refereeUserNum);
            pstmt.executeUpdate();

            close(pstmt);
            pstmt = null;

            String reservationSql =
                "UPDATE stadium_reservations " +
                "   SET ref_num = NULL " +
                " WHERE ref_num = ? " +
                "   AND TRUNC(res_date) >= TRUNC(SYSDATE)";

            pstmt = conn.prepareStatement(reservationSql);
            pstmt.setLong(1, refereeUserNum);
            pstmt.executeUpdate();

            close(pstmt);
            pstmt = null;

            String matchSql =
                "UPDATE matches " +
                "   SET ref_num = NULL " +
                " WHERE ref_num = ? " +
                "   AND status IN (1, 2)";

            pstmt = conn.prepareStatement(matchSql);
            pstmt.setLong(1, refereeUserNum);
            pstmt.executeUpdate();

        } finally {
            close(pstmt);
        }
    }

    private int countActiveFutureMatches(Connection conn, long refereeUserNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT COUNT(*) " +
                "  FROM matches m " +
                "  JOIN stadium_reservations sr ON sr.res_num = m.res_num " +
                "  JOIN stadiums st ON st.stadium_num = sr.stadium_num " +
                " WHERE (m.ref_num = ? OR sr.ref_num = ? OR st.user_num = ?) " +
                "   AND m.status IN (1, 2) " +
                "   AND TRUNC(sr.res_date) >= TRUNC(SYSDATE)";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, refereeUserNum);
            pstmt.setLong(2, refereeUserNum);
            pstmt.setLong(3, refereeUserNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt(1);
            }

            return 0;

        } finally {
            close(rs);
            close(pstmt);
        }
    }

    private String activeFutureMatchCountSql(String userNumExpr) {
        return ""
            + "SELECT COUNT(*) "
            + "  FROM matches m "
            + "  JOIN stadium_reservations sr ON sr.res_num = m.res_num "
            + "  JOIN stadiums st ON st.stadium_num = sr.stadium_num "
            + " WHERE (m.ref_num = " + userNumExpr + " OR sr.ref_num = " + userNumExpr + " OR st.user_num = " + userNumExpr + ") "
            + "   AND m.status IN (1, 2) "
            + "   AND TRUNC(sr.res_date) >= TRUNC(SYSDATE)";
    }

    private String pendingRecordCountSql(String userNumExpr) {
        return ""
            + "SELECT COUNT(*) "
            + "  FROM matches m "
            + "  JOIN stadium_reservations sr ON sr.res_num = m.res_num "
            + "  JOIN stadiums st ON st.stadium_num = sr.stadium_num "
            + " WHERE (m.ref_num = " + userNumExpr + " OR sr.ref_num = " + userNumExpr + " OR st.user_num = " + userNumExpr + ") "
            + "   AND m.status = 2 "
            + "   AND TRUNC(sr.res_date) <= TRUNC(SYSDATE) "
            + "   AND NOT EXISTS (SELECT 1 FROM match_results mr WHERE mr.match_num = m.match_num)";
    }

    private int selectInt(String sql, int value) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int result = 0;

        try {
            conn = DBUtil.getConnection();

            pstmt = conn.prepareStatement(sql);

            if (sql.indexOf("?") >= 0) {
                pstmt.setInt(1, value);
            }

            rs = pstmt.executeQuery();

            if (rs.next()) {
                result = rs.getInt(1);
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return result;
    }

    private void insertNotification(Connection conn, long userNum,
                                    String title, String content) throws Exception {
        PreparedStatement pstmt = null;

        try {
            String sql =
                "INSERT INTO notification ( " +
                "    notification_num, user_num, title, content, " +
                "    notification_type, is_read, created_at " +
                ") VALUES ( " +
                "    notification_seq.NEXTVAL, ?, ?, ?, 9, 0, SYSDATE " +
                ")";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, userNum);
            pstmt.setString(2, title);
            pstmt.setString(3, content);
            pstmt.executeUpdate();

        } finally {
            close(pstmt);
        }
    }

    private void close(ResultSet rs) {
        if (rs != null) {
            try {
                rs.close();
            } catch (Exception ignored) {}
        }
    }

    private void close(PreparedStatement pstmt) {
        if (pstmt != null) {
            try {
                pstmt.close();
            } catch (Exception ignored) {}
        }
    }
}