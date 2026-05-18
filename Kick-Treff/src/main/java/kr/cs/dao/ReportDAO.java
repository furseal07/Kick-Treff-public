package kr.cs.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.cs.vo.ReportVO;
import kr.util.DBUtil;

/**
 * 관리자 신고 관리 DAO
 *
 * REPORT.status      : 1=PROCESSING, 2=COMPLETED, 3=REJECTED
 * REPORT.report_type : '1'=게시글, '2'=댓글, '3'=회원
 */
public class ReportDAO {

    private static final ReportDAO instance = new ReportDAO();

    public static ReportDAO getInstance() {
        return instance;
    }

    private ReportDAO() {}

    public int getReportCount(String status, String reportType,
                              String searchType, String keyword) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;
        int cnt = 0;

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();
            sql.append("SELECT COUNT(*) ");
            sql.append("  FROM report r ");
            sql.append("  JOIN users reporter ON r.user_num = reporter.user_num ");
            sql.append("  LEFT JOIN users target_user ON r.target_id = target_user.user_num ");
            sql.append(" WHERE 1=1 ");
            appendCondition(sql, status, reportType, searchType, keyword);

            pstmt = conn.prepareStatement(sql.toString());
            cnt = bindCondition(pstmt, cnt, status, reportType, searchType, keyword);

            rs = pstmt.executeQuery();
            if (rs.next()) {
                count = rs.getInt(1);
            }
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return count;
    }

    public List<ReportVO> getReportList(int start, int end,
                                        String status, String reportType,
                                        String sort, String searchType, String keyword) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<ReportVO> list = new ArrayList<>();
        int cnt = 0;

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();
            sql.append("SELECT * FROM ( ");
            sql.append("  SELECT a.*, ROWNUM rnum FROM ( ");
            sql.append("    SELECT r.report_num, r.user_num, r.target_id, r.report_type, ");
            sql.append("           r.reason, r.status, r.created_at, r.response, r.processed_at, ");
            sql.append("           reporter.nickname AS reporter_nickname, ");
            sql.append("           reporter.login_id AS reporter_login_id, ");
            sql.append("           target_user.nickname AS target_nickname, ");
            sql.append("           target_user.login_id AS target_login_id, ");
            sql.append("           NVL(target_user.status, 0) AS target_status, ");
            sql.append("           NVL(target_user.role, 0) AS target_role ");
            sql.append("      FROM report r ");
            sql.append("      JOIN users reporter ON r.user_num = reporter.user_num ");
            sql.append("      LEFT JOIN users target_user ON r.target_id = target_user.user_num ");
            sql.append("     WHERE 1=1 ");
            appendCondition(sql, status, reportType, searchType, keyword);
            sql.append(getOrderSql(sort));
            sql.append("  ) a ");
            sql.append(") WHERE rnum >= ? AND rnum <= ? ");

            pstmt = conn.prepareStatement(sql.toString());
            cnt = bindCondition(pstmt, cnt, status, reportType, searchType, keyword);
            pstmt.setInt(++cnt, start);
            pstmt.setInt(++cnt, end);

            rs = pstmt.executeQuery();
            while (rs.next()) {
                list.add(mapReport(rs));
            }
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return list;
    }

    public ReportVO getReport(long reportNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        ReportVO report = null;

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();
            sql.append("SELECT r.report_num, r.user_num, r.target_id, r.report_type, ");
            sql.append("       r.reason, r.status, r.created_at, r.response, r.processed_at, ");
            sql.append("       reporter.nickname AS reporter_nickname, ");
            sql.append("       reporter.login_id AS reporter_login_id, ");
            sql.append("       target_user.nickname AS target_nickname, ");
            sql.append("       target_user.login_id AS target_login_id, ");
            sql.append("       NVL(target_user.status, 0) AS target_status, ");
            sql.append("       NVL(target_user.role, 0) AS target_role ");
            sql.append("  FROM report r ");
            sql.append("  JOIN users reporter ON r.user_num = reporter.user_num ");
            sql.append("  LEFT JOIN users target_user ON r.target_id = target_user.user_num ");
            sql.append(" WHERE r.report_num = ? ");

            pstmt = conn.prepareStatement(sql.toString());
            pstmt.setLong(1, reportNum);

            rs = pstmt.executeQuery();
            if (rs.next()) {
                report = mapReport(rs);
            }
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return report;
    }

    public int getStatusCount(int status) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;

        try {
            conn = DBUtil.getConnection();

            String sql = "SELECT COUNT(*) FROM report WHERE status = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, status);

            rs = pstmt.executeQuery();
            if (rs.next()) {
                count = rs.getInt(1);
            }
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return count;
    }

    /**
     * 신고 처리 저장.
     * processStatus: 2=처리완료, 3=반려
     * sanctionDays : 0=제재 없음, 7=7일, 30=30일, 9999=영구 정지 처리
     */
    public void processReport(long reportNum, int processStatus,
                              String response, int sanctionDays) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            long targetUserNum = 0;

            String selectSql = "SELECT target_id FROM report WHERE report_num = ? FOR UPDATE";
            pstmt = conn.prepareStatement(selectSql);
            pstmt.setLong(1, reportNum);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                targetUserNum = rs.getLong("target_id");
            }

            DBUtil.executeClose(rs, pstmt, null);
            rs = null;
            pstmt = null;

            String updateReportSql = "UPDATE report "
                    + "   SET status = ?, response = ?, processed_at = SYSDATE "
                    + " WHERE report_num = ?";
            pstmt = conn.prepareStatement(updateReportSql);
            pstmt.setInt(1, processStatus);
            pstmt.setString(2, response);
            pstmt.setLong(3, reportNum);
            pstmt.executeUpdate();

            DBUtil.executeClose(null, pstmt, null);
            pstmt = null;

            if (processStatus == 2 && sanctionDays > 0 && targetUserNum > 0) {
                String updateUserSql;

                if (sanctionDays == 9999) {
                    updateUserSql = "UPDATE users "
                            + "   SET status = 2, "
                            + "       suspended_until = TO_DATE('9999-12-31', 'YYYY-MM-DD'), "
                            + "       updated_at = SYSDATE "
                            + " WHERE user_num = ? AND role <> 9";
                    pstmt = conn.prepareStatement(updateUserSql);
                    pstmt.setLong(1, targetUserNum);
                } else {
                    updateUserSql = "UPDATE users "
                            + "   SET status = 2, "
                            + "       suspended_until = SYSDATE + ?, "
                            + "       updated_at = SYSDATE "
                            + " WHERE user_num = ? AND role <> 9";
                    pstmt = conn.prepareStatement(updateUserSql);
                    pstmt.setInt(1, sanctionDays);
                    pstmt.setLong(2, targetUserNum);
                }

                pstmt.executeUpdate();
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

    private void appendCondition(StringBuilder sql, String status, String reportType,
                                 String searchType, String keyword) {
        if (status != null && status.length() > 0) {
            sql.append(" AND r.status = ? ");
        }

        if (reportType != null && reportType.length() > 0) {
            sql.append(" AND r.report_type = ? ");
        }

        if (keyword != null && keyword.trim().length() > 0) {
            if ("reporter".equals(searchType)) {
                sql.append(" AND reporter.nickname LIKE '%' || ? || '%' ");
            } else if ("target".equals(searchType)) {
                sql.append(" AND target_user.nickname LIKE '%' || ? || '%' ");
            } else if ("reason".equals(searchType)) {
                sql.append(" AND r.reason LIKE '%' || ? || '%' ");
            } else {
                sql.append(" AND (reporter.nickname LIKE '%' || ? || '%' ");
                sql.append("      OR target_user.nickname LIKE '%' || ? || '%' ");
                sql.append("      OR r.reason LIKE '%' || ? || '%') ");
            }
        }
    }

    private int bindCondition(PreparedStatement pstmt, int cnt, String status, String reportType,
                              String searchType, String keyword) throws Exception {
        if (status != null && status.length() > 0) {
            pstmt.setInt(++cnt, Integer.parseInt(status));
        }

        if (reportType != null && reportType.length() > 0) {
            pstmt.setString(++cnt, reportType);
        }

        if (keyword != null && keyword.trim().length() > 0) {
            String trimmed = keyword.trim();

            if ("reporter".equals(searchType)
                    || "target".equals(searchType)
                    || "reason".equals(searchType)) {
                pstmt.setString(++cnt, trimmed);
            } else {
                pstmt.setString(++cnt, trimmed);
                pstmt.setString(++cnt, trimmed);
                pstmt.setString(++cnt, trimmed);
            }
        }

        return cnt;
    }

    private String getOrderSql(String sort) {
        if ("oldest".equals(sort)) {
            return " ORDER BY r.report_num ASC ";
        }

        if ("processed".equals(sort)) {
            return " ORDER BY r.processed_at DESC NULLS LAST, r.report_num DESC ";
        }

        return " ORDER BY r.report_num DESC ";
    }

    private ReportVO mapReport(ResultSet rs) throws Exception {
        ReportVO vo = new ReportVO();

        vo.setReport_num(rs.getLong("report_num"));
        vo.setUser_num(rs.getLong("user_num"));
        vo.setTarget_id(rs.getLong("target_id"));
        vo.setReport_type(rs.getString("report_type"));
        vo.setReason(rs.getString("reason"));
        vo.setStatus(rs.getInt("status"));
        vo.setCreated_at(rs.getDate("created_at"));
        vo.setResponse(rs.getString("response"));
        vo.setProcessed_at(rs.getDate("processed_at"));

        vo.setReporterNickname(rs.getString("reporter_nickname"));
        vo.setReporterLoginId(rs.getString("reporter_login_id"));
        vo.setTargetNickname(rs.getString("target_nickname"));
        vo.setTargetLoginId(rs.getString("target_login_id"));
        vo.setTargetStatus(rs.getInt("target_status"));
        vo.setTargetRole(rs.getInt("target_role"));

        return vo;
    }
}