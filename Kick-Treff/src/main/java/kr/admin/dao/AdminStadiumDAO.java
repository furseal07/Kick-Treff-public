package kr.admin.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.admin.vo.AdminRefereeVO;
import kr.admin.vo.AdminStadiumVO;
import kr.util.DBUtil;

/**
 * 관리자 구장 관리 DAO
 *
 * STADIUMS.status : 1=AVAILABLE, 2=SUSPENDED, 3=DELETED
 * STADIUMS.s_type : 1=축구, 2=풋살
 */
public class AdminStadiumDAO {

    private static final AdminStadiumDAO instance = new AdminStadiumDAO();

    public static AdminStadiumDAO getInstance() {
        return instance;
    }

    private AdminStadiumDAO() {}

    public int getStadiumCount(String status, String sportType, String keyword) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;
        int index = 0;

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();
            sql.append("SELECT COUNT(*) ");
            sql.append("  FROM stadiums s ");
            sql.append("  LEFT JOIN users ref ON s.user_num = ref.user_num ");
            sql.append(" WHERE 1=1 ");
            appendCondition(sql, status, sportType, keyword);

            pstmt = conn.prepareStatement(sql.toString());
            index = bindCondition(pstmt, index, status, sportType, keyword);

            rs = pstmt.executeQuery();
            if (rs.next()) {
                count = rs.getInt(1);
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return count;
    }

    public List<AdminStadiumVO> getStadiumList(int start, int end,
                                                String status, String sportType,
                                                String keyword, String sort) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<AdminStadiumVO> list = new ArrayList<>();
        int index = 0;

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();
            sql.append("SELECT * FROM ( ");
            sql.append("  SELECT a.*, ROWNUM rnum FROM ( ");
            sql.append("    SELECT s.stadium_num, s.name, s.address, s.photo, s.status, ");
            sql.append("           s.descri, s.phone, s.s_type, s.open_time, s.close_time, s.fee, ");
            sql.append("           NVL(s.user_num, 0) AS ref_user_num, ");
            sql.append("           ref.nickname AS ref_nickname, ref.login_id AS ref_login_id, ");
            sql.append("           NVL(ref.status, 0) AS ref_status, ");
            sql.append("           (SELECT COUNT(*) ");
            sql.append("              FROM stadium_reservations sr ");
            sql.append("             WHERE sr.stadium_num = s.stadium_num) AS reservation_count, ");
            sql.append("           (SELECT COUNT(*) ");
            sql.append("              FROM stadium_reservations sr ");
            sql.append("             WHERE sr.stadium_num = s.stadium_num ");
            sql.append("               AND TRUNC(sr.res_date) >= TRUNC(SYSDATE)) AS upcoming_reservation_count ");
            sql.append("      FROM stadiums s ");
            sql.append("      LEFT JOIN users ref ON s.user_num = ref.user_num ");
            sql.append("     WHERE 1=1 ");
            appendCondition(sql, status, sportType, keyword);
            sql.append(getOrderSql(sort));
            sql.append("  ) a ");
            sql.append(") WHERE rnum >= ? AND rnum <= ? ");

            pstmt = conn.prepareStatement(sql.toString());
            index = bindCondition(pstmt, index, status, sportType, keyword);
            pstmt.setInt(++index, start);
            pstmt.setInt(++index, end);

            rs = pstmt.executeQuery();
            while (rs.next()) {
                list.add(mapStadium(rs));
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return list;
    }

    public AdminStadiumVO getStadium(long stadiumNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        AdminStadiumVO stadium = null;

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();
            sql.append("SELECT s.stadium_num, s.name, s.address, s.photo, s.status, ");
            sql.append("       s.descri, s.phone, s.s_type, s.open_time, s.close_time, s.fee, ");
            sql.append("       NVL(s.user_num, 0) AS ref_user_num, ");
            sql.append("       ref.nickname AS ref_nickname, ref.login_id AS ref_login_id, ");
            sql.append("       NVL(ref.status, 0) AS ref_status, ");
            sql.append("       0 AS reservation_count, 0 AS upcoming_reservation_count ");
            sql.append("  FROM stadiums s ");
            sql.append("  LEFT JOIN users ref ON s.user_num = ref.user_num ");
            sql.append(" WHERE s.stadium_num = ? ");

            pstmt = conn.prepareStatement(sql.toString());
            pstmt.setLong(1, stadiumNum);

            rs = pstmt.executeQuery();
            if (rs.next()) {
                stadium = mapStadium(rs);
            }

            close(rs);
            close(pstmt);
            rs = null;
            pstmt = null;

            if (stadium != null) {
                fillStadiumStats(conn, stadium);
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return stadium;
    }

    public int getStatusCount(int status) throws Exception {
        return selectInt("SELECT COUNT(*) FROM stadiums WHERE status = ?", status);
    }

    public int getSportTypeCount(int sportType) throws Exception {
        return selectInt("SELECT COUNT(*) FROM stadiums WHERE s_type = ?", sportType);
    }
    
    public List<AdminRefereeVO> getActiveRefereeList() throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<AdminRefereeVO> list = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT u.user_num, u.login_id, u.name, u.nickname, u.email, u.phone, u.status, " +
                "       (SELECT COUNT(*) FROM stadiums s WHERE s.user_num = u.user_num AND s.status <> 3) AS assigned_count " +
                "  FROM users u " +
                " WHERE u.role = 3 " +
                "   AND u.status = 1 " +
                " ORDER BY u.nickname ASC, u.user_num ASC";

            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                AdminRefereeVO vo = new AdminRefereeVO();
                vo.setUserNum(rs.getLong("user_num"));
                vo.setLoginId(rs.getString("login_id"));
                vo.setName(rs.getString("name"));
                vo.setNickname(rs.getString("nickname"));
                vo.setEmail(rs.getString("email"));
                vo.setPhone(rs.getString("phone"));
                vo.setStatus(rs.getInt("status"));
                vo.setAssignedStadiumCount(rs.getInt("assigned_count"));

                list.add(vo);
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return list;
    }

    public int insertStadium(AdminStadiumVO stadium) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int stadiumNum = 0;

        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            if (isDuplicatedStadiumName(conn, stadium.getName(), 0)) {
                throw new IllegalStateException("DUPLICATED_STADIUM_NAME");
            }

            if (!isActiveReferee(conn, stadium.getRefUserNum())) {
                throw new IllegalStateException("INVALID_REFEREE");
            }

            String sql =
                "INSERT INTO stadiums ( " +
                "    stadium_num, name, address, photo, status, descri, phone, " +
                "    s_type, open_time, close_time, fee, user_num " +
                ") VALUES ( " +
                "    stadiums_seq.NEXTVAL, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ? " +
                ")";

            pstmt = conn.prepareStatement(sql, new String[] {"stadium_num"});
            pstmt.setString(1, stadium.getName());
            pstmt.setString(2, stadium.getAddress());
            pstmt.setString(3, stadium.getPhoto());
            pstmt.setInt(4, stadium.getStatus());
            pstmt.setString(5, stadium.getDescri());
            pstmt.setString(6, stadium.getPhone());
            pstmt.setInt(7, stadium.getSportType());
            pstmt.setInt(8, stadium.getOpenTime());
            pstmt.setInt(9, stadium.getCloseTime());
            pstmt.setInt(10, stadium.getFee());
            pstmt.setLong(11, stadium.getRefUserNum());

            pstmt.executeUpdate();

            rs = pstmt.getGeneratedKeys();
            if (rs.next()) {
                stadiumNum = rs.getInt(1);
            }

            if (stadiumNum <= 0) {
                close(rs);
                close(pstmt);
                rs = null;
                pstmt = null;

                pstmt = conn.prepareStatement("SELECT stadiums_seq.CURRVAL FROM dual");
                rs = pstmt.executeQuery();

                if (rs.next()) {
                    stadiumNum = rs.getInt(1);
                }
            }

            close(rs);
            close(pstmt);
            rs = null;
            pstmt = null;

            insertNotification(
                    conn,
                    stadium.getRefUserNum(),
                    "구장 배정",
                    stadium.getName() + " 구장에 담당 심판으로 배정되었습니다."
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

        return stadiumNum;
    }

    public void updateStadium(AdminStadiumVO stadium, String reason) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            AdminStadiumVO before = getStadiumForUpdate(conn, stadium.getStadiumNum());

            if (before == null) {
                throw new IllegalStateException("NOT_FOUND");
            }

            if (isDuplicatedStadiumName(conn, stadium.getName(), stadium.getStadiumNum())) {
                throw new IllegalStateException("DUPLICATED_STADIUM_NAME");
            }

            if (!isActiveReferee(conn, stadium.getRefUserNum())) {
                throw new IllegalStateException("INVALID_REFEREE");
            }

            String sql =
                "UPDATE stadiums " +
                "   SET name = ?, " +
                "       address = ?, " +
                "       photo = ?, " +
                "       status = ?, " +
                "       descri = ?, " +
                "       phone = ?, " +
                "       s_type = ?, " +
                "       open_time = ?, " +
                "       close_time = ?, " +
                "       fee = ?, " +
                "       user_num = ? " +
                " WHERE stadium_num = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, stadium.getName());
            pstmt.setString(2, stadium.getAddress());
            pstmt.setString(3, stadium.getPhoto());
            pstmt.setInt(4, stadium.getStatus());
            pstmt.setString(5, stadium.getDescri());
            pstmt.setString(6, stadium.getPhone());
            pstmt.setInt(7, stadium.getSportType());
            pstmt.setInt(8, stadium.getOpenTime());
            pstmt.setInt(9, stadium.getCloseTime());
            pstmt.setInt(10, stadium.getFee());
            pstmt.setLong(11, stadium.getRefUserNum());
            pstmt.setLong(12, stadium.getStadiumNum());

            pstmt.executeUpdate();

            close(pstmt);
            pstmt = null;

            if (before.getRefUserNum() != stadium.getRefUserNum()) {
                updateFutureRefAssignment(conn, stadium.getStadiumNum(), stadium.getRefUserNum());

                if (before.getRefUserNum() > 0) {
                    insertNotification(
                            conn,
                            before.getRefUserNum(),
                            "구장 배정 변경",
                            before.getName() + " 구장의 담당 심판 배정이 해제되었습니다. 사유: " + reason
                    );
                }

                insertNotification(
                        conn,
                        stadium.getRefUserNum(),
                        "구장 배정",
                        stadium.getName() + " 구장에 담당 심판으로 배정되었습니다. 사유: " + reason
                );
            } else {
                insertNotification(
                        conn,
                        stadium.getRefUserNum(),
                        "구장 정보 수정",
                        stadium.getName() + " 구장 정보가 수정되었습니다. 사유: " + reason
                );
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

    private AdminStadiumVO getStadiumForUpdate(Connection conn, long stadiumNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        AdminStadiumVO stadium = null;

        try {
            String sql =
                "SELECT s.stadium_num, s.name, s.address, s.photo, s.status, " +
                "       s.descri, s.phone, s.s_type, s.open_time, s.close_time, s.fee, " +
                "       NVL(s.user_num, 0) AS ref_user_num, " +
                "       ref.nickname AS ref_nickname, ref.login_id AS ref_login_id, " +
                "       NVL(ref.status, 0) AS ref_status, " +
                "       0 AS reservation_count, 0 AS upcoming_reservation_count " +
                "  FROM stadiums s " +
                "  LEFT JOIN users ref ON s.user_num = ref.user_num " +
                " WHERE s.stadium_num = ? " +
                "   FOR UPDATE";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, stadiumNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                stadium = mapStadium(rs);
            }

            return stadium;

        } finally {
            close(rs);
            close(pstmt);
        }
    }

    private boolean isDuplicatedStadiumName(Connection conn, String name, long excludeStadiumNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT COUNT(*) " +
                "  FROM stadiums " +
                " WHERE name = ? " +
                "   AND status <> 3 " +
                "   AND stadium_num <> ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, name);
            pstmt.setLong(2, excludeStadiumNum);

            rs = pstmt.executeQuery();

            return rs.next() && rs.getInt(1) > 0;

        } finally {
            close(rs);
            close(pstmt);
        }
    }

    private boolean isActiveReferee(Connection conn, long userNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT COUNT(*) " +
                "  FROM users " +
                " WHERE user_num = ? " +
                "   AND role = 3 " +
                "   AND status = 1";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, userNum);

            rs = pstmt.executeQuery();

            return rs.next() && rs.getInt(1) > 0;

        } finally {
            close(rs);
            close(pstmt);
        }
    }

    private void updateFutureRefAssignment(Connection conn, long stadiumNum, long newRefUserNum) throws Exception {
        PreparedStatement pstmt = null;

        try {
            String updateReservationSql =
                "UPDATE stadium_reservations " +
                "   SET ref_num = ? " +
                " WHERE stadium_num = ? " +
                "   AND TRUNC(res_date) >= TRUNC(SYSDATE) " +
                "   AND status = 1";

            pstmt = conn.prepareStatement(updateReservationSql);
            pstmt.setLong(1, newRefUserNum);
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
            pstmt.setLong(1, newRefUserNum);
            pstmt.setLong(2, stadiumNum);
            pstmt.executeUpdate();

        } finally {
            close(pstmt);
        }
    }

    /**
     * 구장 상태 변경.
     * status=3(DELETED)은 진행/예정 매치가 있으면 차단한다.
     */
    public void updateStadiumStatus(long stadiumNum, int newStatus, String reason) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            long refUserNum = 0;

            String selectSql = "SELECT NVL(user_num, 0) AS ref_user_num FROM stadiums WHERE stadium_num = ? FOR UPDATE";
            pstmt = conn.prepareStatement(selectSql);
            pstmt.setLong(1, stadiumNum);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                refUserNum = rs.getLong("ref_user_num");
            } else {
                throw new IllegalStateException("NOT_FOUND");
            }

            close(rs);
            close(pstmt);
            rs = null;
            pstmt = null;

            if (newStatus == 3) {
                int activeMatchCount = countActiveMatches(conn, stadiumNum);
                if (activeMatchCount > 0) {
                    throw new IllegalStateException("ACTIVE_MATCH_EXISTS");
                }
            }

            String updateSql;
            if (newStatus == 3) {
                // 폐쇄 처리 시 구장에 연결된 심판을 분리한다.
                updateSql = "UPDATE stadiums SET status = ?, user_num = NULL WHERE stadium_num = ?";
            } else {
                updateSql = "UPDATE stadiums SET status = ? WHERE stadium_num = ?";
            }

            pstmt = conn.prepareStatement(updateSql);
            pstmt.setInt(1, newStatus);
            pstmt.setLong(2, stadiumNum);
            pstmt.executeUpdate();

            close(pstmt);
            pstmt = null;

            if (refUserNum > 0) {
                insertNotification(
                        conn,
                        refUserNum,
                        "구장 상태 변경",
                        "소속 구장 상태가 " + statusLabel(newStatus) + " 상태로 변경되었습니다. 사유: " + reason
                );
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

    private void appendCondition(StringBuilder sql, String status, String sportType, String keyword) {
        if (status != null && status.length() > 0) {
            sql.append(" AND s.status = ? ");
        }

        if (sportType != null && sportType.length() > 0) {
            sql.append(" AND s.s_type = ? ");
        }

        if (keyword != null && keyword.trim().length() > 0) {
            sql.append(" AND (s.name LIKE '%' || ? || '%' ");
            sql.append("      OR s.address LIKE '%' || ? || '%' ");
            sql.append("      OR ref.nickname LIKE '%' || ? || '%' ");
            sql.append("      OR ref.login_id LIKE '%' || ? || '%') ");
        }
    }

    private int bindCondition(PreparedStatement pstmt, int index,
                              String status, String sportType, String keyword) throws Exception {
        if (status != null && status.length() > 0) {
            pstmt.setInt(++index, Integer.parseInt(status));
        }

        if (sportType != null && sportType.length() > 0) {
            pstmt.setInt(++index, Integer.parseInt(sportType));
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
        if ("name".equals(sort)) {
            return " ORDER BY s.name ASC, s.stadium_num DESC ";
        }

        if ("fee".equals(sort)) {
            return " ORDER BY s.fee ASC, s.stadium_num DESC ";
        }

        if ("status".equals(sort)) {
            return " ORDER BY s.status ASC, s.stadium_num DESC ";
        }

        return " ORDER BY s.stadium_num DESC ";
    }

    private AdminStadiumVO mapStadium(ResultSet rs) throws Exception {
        AdminStadiumVO vo = new AdminStadiumVO();

        vo.setStadiumNum(rs.getLong("stadium_num"));
        vo.setName(rs.getString("name"));
        vo.setAddress(rs.getString("address"));
        vo.setPhoto(rs.getString("photo"));
        vo.setStatus(rs.getInt("status"));
        vo.setDescri(rs.getString("descri"));
        vo.setPhone(rs.getString("phone"));
        vo.setSportType(rs.getInt("s_type"));
        vo.setOpenTime(rs.getInt("open_time"));
        vo.setCloseTime(rs.getInt("close_time"));
        vo.setFee(rs.getInt("fee"));

        vo.setRefUserNum(rs.getLong("ref_user_num"));
        vo.setRefNickname(rs.getString("ref_nickname"));
        vo.setRefLoginId(rs.getString("ref_login_id"));
        vo.setRefStatus(rs.getInt("ref_status"));

        vo.setReservationCount(rs.getInt("reservation_count"));
        vo.setUpcomingReservationCount(rs.getInt("upcoming_reservation_count"));

        return vo;
    }

    private void fillStadiumStats(Connection conn, AdminStadiumVO stadium) throws Exception {
        int stadiumNum = (int) stadium.getStadiumNum();

        stadium.setReservationCount(selectInt(conn,
                "SELECT COUNT(*) FROM stadium_reservations WHERE stadium_num = ?",
                stadiumNum));

        stadium.setUpcomingReservationCount(selectInt(conn,
                "SELECT COUNT(*) FROM stadium_reservations WHERE stadium_num = ? AND TRUNC(res_date) >= TRUNC(SYSDATE)",
                stadiumNum));

        stadium.setRecruitingMatchCount(selectInt(conn,
                "SELECT COUNT(*) " +
                "  FROM matches m JOIN stadium_reservations sr ON m.res_num = sr.res_num " +
                " WHERE sr.stadium_num = ? AND m.status = 1",
                stadiumNum));

        stadium.setConfirmedMatchCount(selectInt(conn,
                "SELECT COUNT(*) " +
                "  FROM matches m JOIN stadium_reservations sr ON m.res_num = sr.res_num " +
                " WHERE sr.stadium_num = ? AND m.status = 2",
                stadiumNum));

        stadium.setCompletedMatchCount(selectInt(conn,
                "SELECT COUNT(*) " +
                "  FROM matches m JOIN stadium_reservations sr ON m.res_num = sr.res_num " +
                " WHERE sr.stadium_num = ? AND m.status = 3",
                stadiumNum));

        stadium.setCanceledMatchCount(selectInt(conn,
                "SELECT COUNT(*) " +
                "  FROM matches m JOIN stadium_reservations sr ON m.res_num = sr.res_num " +
                " WHERE sr.stadium_num = ? AND m.status = 4",
                stadiumNum));

        stadium.setActiveFutureMatchCount(selectInt(conn,
                "SELECT COUNT(*) " +
                "  FROM matches m JOIN stadium_reservations sr ON m.res_num = sr.res_num " +
                " WHERE sr.stadium_num = ? " +
                "   AND m.status IN (1, 2) " +
                "   AND TRUNC(sr.res_date) >= TRUNC(SYSDATE)",
                stadiumNum));
    }

    private int countActiveMatches(Connection conn, long stadiumNum) throws Exception {
        return selectInt(conn,
                "SELECT COUNT(*) " +
                "  FROM matches m JOIN stadium_reservations sr ON m.res_num = sr.res_num " +
                " WHERE sr.stadium_num = ? " +
                "   AND m.status IN (1, 2)",
                (int) stadiumNum);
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
            String sql = "INSERT INTO notification ( "
                       + "    notification_num, user_num, title, content, "
                       + "    notification_type, is_read, created_at "
                       + ") VALUES ( "
                       + "    notification_seq.NEXTVAL, ?, ?, ?, 9, 0, SYSDATE "
                       + ")";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, userNum);
            pstmt.setString(2, title);
            pstmt.setString(3, content);
            pstmt.executeUpdate();
        } finally {
            close(pstmt);
        }
    }

    private String statusLabel(int status) {
        if (status == 1) return "AVAILABLE";
        if (status == 2) return "SUSPENDED";
        if (status == 3) return "DELETED";
        return "UNKNOWN";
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