package kr.admin.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.admin.vo.AdminUserVO;
import kr.util.DBUtil;

/**
 * 관리자 회원 관리 DAO
 */
public class AdminUserDAO {

    private static final AdminUserDAO instance = new AdminUserDAO();

    public static AdminUserDAO getInstance() {
        return instance;
    }

    private AdminUserDAO() {}

    public int getUserCount(String status, String roleFilter,
                            String searchType, String keyword) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        int count = 0;
        int index = 0;

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();
            sql.append("SELECT COUNT(*) ");
            sql.append(buildBaseFromSql());
            sql.append(" WHERE 1=1 ");

            appendCondition(sql, status, roleFilter, searchType, keyword);

            pstmt = conn.prepareStatement(sql.toString());
            index = bindCondition(pstmt, index, status, roleFilter, searchType, keyword);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                count = rs.getInt(1);
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return count;
    }

    public List<AdminUserVO> getUserList(int start, int end,
                                         String status, String roleFilter,
                                         String sort,
                                         String searchType, String keyword) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        List<AdminUserVO> list = new ArrayList<>();
        int index = 0;

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();

            sql.append("SELECT * FROM ( ");
            sql.append("  SELECT a.*, ROWNUM rnum FROM ( ");
            sql.append("    SELECT ");
            sql.append(buildSelectColumns());
            sql.append(buildBaseFromSql());
            sql.append("     WHERE 1=1 ");

            appendCondition(sql, status, roleFilter, searchType, keyword);

            sql.append(getOrderSql(sort));
            sql.append("  ) a ");
            sql.append(") WHERE rnum >= ? AND rnum <= ? ");

            pstmt = conn.prepareStatement(sql.toString());

            index = bindCondition(pstmt, index, status, roleFilter, searchType, keyword);
            pstmt.setInt(++index, start);
            pstmt.setInt(++index, end);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                list.add(mapUser(rs));
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return list;
    }

    public AdminUserVO getUserDetail(long userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        AdminUserVO user = null;

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();
            sql.append("SELECT ");
            sql.append(buildSelectColumns());
            sql.append(buildBaseFromSql());
            sql.append(" WHERE u.user_num = ? ");

            pstmt = conn.prepareStatement(sql.toString());
            pstmt.setLong(1, userNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                user = mapUser(rs);
            }

            close(rs);
            close(pstmt);
            rs = null;
            pstmt = null;

            if (user != null) {
                fillUserStats(conn, user);
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return user;
    }

    public int getStatusCount(int status) throws Exception {
        return selectInt("SELECT COUNT(*) FROM users WHERE status = ?", status);
    }

    public int getRoleCount(String roleFilter) throws Exception {
        return getUserCount("", roleFilter, "", "");
    }

    public void updateUserStatus(long adminUserNum, long targetUserNum,
                                 int newStatus, int suspensionDays,
                                 String reason) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            int targetRole = 0;
            int currentStatus = 0;

            String selectSql = "SELECT role, status FROM users WHERE user_num = ? FOR UPDATE";
            pstmt = conn.prepareStatement(selectSql);
            pstmt.setLong(1, targetUserNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                targetRole = rs.getInt("role");
                currentStatus = rs.getInt("status");
            } else {
                throw new IllegalStateException("NOT_FOUND");
            }

            close(rs);
            close(pstmt);
            rs = null;
            pstmt = null;

            if (targetRole == 9) {
                throw new IllegalStateException("ADMIN_PROTECTED");
            }

            if (newStatus == 1) {
                String sql =
                    "UPDATE users " +
                    "   SET status = 1, " +
                    "       suspended_until = NULL, " +
                    "       updated_at = SYSDATE " +
                    " WHERE user_num = ?";

                pstmt = conn.prepareStatement(sql);
                pstmt.setLong(1, targetUserNum);
                pstmt.executeUpdate();

                close(pstmt);
                pstmt = null;

                insertNotification(
                        conn,
                        targetUserNum,
                        "계정 상태가 정상 이용 상태로 변경되었습니다.",
                        "관리자에 의해 계정 상태가 ACTIVE로 변경되었습니다. 사유: " + reason
                );

            } else if (newStatus == 2) {
                String sql;

                if (suspensionDays == 9999) {
                    sql =
                        "UPDATE users " +
                        "   SET status = 2, " +
                        "       suspended_until = TO_DATE('9999-12-31', 'YYYY-MM-DD'), " +
                        "       updated_at = SYSDATE " +
                        " WHERE user_num = ?";
                    pstmt = conn.prepareStatement(sql);
                    pstmt.setLong(1, targetUserNum);

                } else {
                    sql =
                        "UPDATE users " +
                        "   SET status = 2, " +
                        "       suspended_until = SYSDATE + ?, " +
                        "       updated_at = SYSDATE " +
                        " WHERE user_num = ?";
                    pstmt = conn.prepareStatement(sql);
                    pstmt.setInt(1, suspensionDays);
                    pstmt.setLong(2, targetUserNum);
                }

                pstmt.executeUpdate();

                close(pstmt);
                pstmt = null;

                insertNotification(
                        conn,
                        targetUserNum,
                        "계정이 정지되었습니다.",
                        "관리자에 의해 계정이 SUSPENDED 상태로 변경되었습니다. 사유: " + reason
                );

            } else if (newStatus == 3) {
                String deleteNickname = "탈퇴회원_" + targetUserNum;
                String deleteEmail = "deleted_" + targetUserNum + "@deleted.local";

                String sql =
                    "UPDATE users " +
                    "   SET status = 3, " +
                    "       name = '탈퇴회원', " +
                    "       nickname = ?, " +
                    "       email = ?, " +
                    "       phone = '000-0000-0000', " +
                    "       zipcode = '00000', " +
                    "       address_basic = '탈퇴 처리', " +
                    "       address_detail = '탈퇴 처리', " +
                    "       suspended_until = NULL, " +
                    "       updated_at = SYSDATE " +
                    " WHERE user_num = ?";

                pstmt = conn.prepareStatement(sql);
                pstmt.setString(1, deleteNickname);
                pstmt.setString(2, deleteEmail);
                pstmt.setLong(3, targetUserNum);
                pstmt.executeUpdate();

                close(pstmt);
                pstmt = null;

                insertNotification(
                        conn,
                        targetUserNum,
                        "계정이 탈퇴 처리되었습니다.",
                        "관리자에 의해 계정이 DELETED 상태로 변경되었습니다. 사유: " + reason
                );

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
            + "u.profile_image, u.role, u.status, u.tier_score, u.point_balance, "
            + "u.suspended_until, u.last_login_at, u.created_at, u.updated_at, "
            + "NVL(cm.clubs_num, 0) AS club_num, "
            + "NVL(cm.club_role, 0) AS club_role, "
            + "c.name AS club_name, "
            + "c.region AS club_region ";
    }

    private String buildBaseFromSql() {
        return ""
            + "  FROM users u "
            + "  LEFT JOIN ( "
            + "        SELECT user_num, "
            + "               MIN(clubs_num) AS clubs_num, "
            + "               MAX(role) AS club_role "
            + "          FROM clubs_member "
            + "         WHERE status = 1 "
            + "         GROUP BY user_num "
            + "  ) cm ON cm.user_num = u.user_num "
            + "  LEFT JOIN clubs c "
            + "    ON c.club_num = cm.clubs_num "
            + "   AND c.status <> 3 ";
    }

    private void appendCondition(StringBuilder sql, String status, String roleFilter,
                                 String searchType, String keyword) {
        if (status != null && status.length() > 0) {
            sql.append(" AND u.status = ? ");
        }

        if (roleFilter != null && roleFilter.length() > 0) {
            if ("USR".equals(roleFilter)) {
                sql.append(" AND u.role = 1 AND NVL(cm.club_role, 0) <> 2 ");
            } else if ("LDR".equals(roleFilter)) {
                sql.append(" AND u.role = 1 AND cm.club_role = 2 ");
            } else if ("REF".equals(roleFilter)) {
                sql.append(" AND u.role = 3 ");
            } else if ("ADM".equals(roleFilter)) {
                sql.append(" AND u.role = 9 ");
            }
        }

        if (keyword != null && keyword.trim().length() > 0) {
            if ("loginId".equals(searchType)) {
                sql.append(" AND u.login_id LIKE '%' || ? || '%' ");
            } else if ("nickname".equals(searchType)) {
                sql.append(" AND u.nickname LIKE '%' || ? || '%' ");
            } else if ("name".equals(searchType)) {
                sql.append(" AND u.name LIKE '%' || ? || '%' ");
            } else if ("email".equals(searchType)) {
                sql.append(" AND u.email LIKE '%' || ? || '%' ");
            } else {
                sql.append(" AND (u.login_id LIKE '%' || ? || '%' ");
                sql.append("      OR u.nickname LIKE '%' || ? || '%' ");
                sql.append("      OR u.name LIKE '%' || ? || '%' ");
                sql.append("      OR u.email LIKE '%' || ? || '%') ");
            }
        }
    }

    private int bindCondition(PreparedStatement pstmt, int index,
                              String status, String roleFilter,
                              String searchType, String keyword) throws Exception {
        if (status != null && status.length() > 0) {
            pstmt.setInt(++index, Integer.parseInt(status));
        }

        if (keyword != null && keyword.trim().length() > 0) {
            String value = keyword.trim();

            if ("loginId".equals(searchType)
                    || "nickname".equals(searchType)
                    || "name".equals(searchType)
                    || "email".equals(searchType)) {
                pstmt.setString(++index, value);
            } else {
                pstmt.setString(++index, value);
                pstmt.setString(++index, value);
                pstmt.setString(++index, value);
                pstmt.setString(++index, value);
            }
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

        if ("suspended".equals(sort)) {
            return " ORDER BY u.suspended_until DESC NULLS LAST, u.user_num DESC ";
        }

        return " ORDER BY u.created_at DESC, u.user_num DESC ";
    }

    private AdminUserVO mapUser(ResultSet rs) throws Exception {
        AdminUserVO vo = new AdminUserVO();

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

        vo.setRole(rs.getInt("role"));
        vo.setStatus(rs.getInt("status"));
        vo.setTierScore(rs.getInt("tier_score"));
        vo.setPointBalance(rs.getInt("point_balance"));
        vo.setSuspendedUntil(rs.getDate("suspended_until"));
        vo.setLastLoginAt(rs.getDate("last_login_at"));
        vo.setCreatedAt(rs.getDate("created_at"));
        vo.setUpdatedAt(rs.getDate("updated_at"));

        vo.setClubNum(rs.getInt("club_num"));
        vo.setClubRole(rs.getInt("club_role"));
        vo.setClubName(rs.getString("club_name"));
        vo.setClubRegion(rs.getString("club_region"));

        return vo;
    }

    private void fillUserStats(Connection conn, AdminUserVO user) throws Exception {
        int userNum = (int) user.getUserNum();

        user.setMatchCount(selectInt(conn,
                "SELECT COUNT(DISTINCT match_num) FROM match_attendance WHERE user_num = ? AND status = 2",
                userNum));

        user.setGoalTotal(selectInt(conn,
                "SELECT NVL(SUM(goal), 0) FROM match_player_records WHERE user_num = ?",
                userNum));

        user.setAssistTotal(selectInt(conn,
                "SELECT NVL(SUM(assist), 0) FROM match_player_records WHERE user_num = ?",
                userNum));

        user.setMomCount(selectInt(conn,
                "SELECT COUNT(*) FROM mom_votes WHERE target_user_num = ?",
                userNum));

        user.setMannerCount(selectInt(conn,
                "SELECT COUNT(*) FROM manner_votes WHERE target_user_id = ?",
                userNum));

        user.setRecordedMatchCount(selectInt(conn,
                "SELECT COUNT(*) FROM match_results WHERE recorded_by = ?",
                userNum));

        user.setReportReceivedCount(selectInt(conn,
                "SELECT COUNT(*) FROM report WHERE target_id = ?",
                userNum));

        user.setReportPendingCount(selectInt(conn,
                "SELECT COUNT(*) FROM report WHERE target_id = ? AND status = 1",
                userNum));

        user.setInquiryCount(selectInt(conn,
                "SELECT COUNT(*) FROM inquiry WHERE user_num = ?",
                userNum));

        user.setPostCount(selectInt(conn,
                "SELECT COUNT(*) FROM post WHERE user_num = ?",
                userNum));

        user.setCommentCount(selectInt(conn,
                "SELECT COUNT(*) FROM comments WHERE user_num = ?",
                userNum));
    }

    private int selectInt(String sql, int value) throws Exception {
        Connection conn = null;

        try {
            conn = DBUtil.getConnection();
            return selectInt(conn, sql, value);

        } finally {
            DBUtil.executeClose(null, null, conn);
        }
    }

    private int selectInt(Connection conn, String sql, int value) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, value);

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