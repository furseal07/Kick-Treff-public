package kr.dashboard.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.text.NumberFormat;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import kr.util.DBUtil;

/**
 * 관리자 메인 대시보드 DAO
 *
 * 역할:
 * - 관리자 대시보드에서 사용하는 요약 통계/최근 목록을 DB에서 조회한다.
 * - 기존 dashboard.jsp의 attribute 구조를 최대한 유지하기 위해 Map/List<Map> 형태로 반환한다.
 *
 * 상태 코드 기준:
 * - USERS.status: 1=ACTIVE, 2=SUSPENDED, 3=DELETED
 * - USERS.role:   1=USR, 3=REF, 9=ADM
 * - MATCHES.status: 1=RECRUITING, 2=CONFIRMED, 3=COMPLETED, 4=CANCELED
 */
public class AdmDashBoardDAO {

    private static final AdmDashBoardDAO instance = new AdmDashBoardDAO();

    public static AdmDashBoardDAO getInstance() {
        return instance;
    }

    private AdmDashBoardDAO() {}

    public String getAdminName(int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        String name = "관리자";

        try {
            conn = DBUtil.getConnection();

            String sql = "SELECT nickname FROM users WHERE user_num = ? AND role = 9";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                name = rs.getString("nickname");
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return name;
    }

    public int getOperatingDays() {
        LocalDate startDate = LocalDate.of(2026, 4, 17);
        return (int) ChronoUnit.DAYS.between(startDate, LocalDate.now()) + 1;
    }

    public int getPendingReportCount() throws Exception {
        return count("SELECT COUNT(*) FROM report WHERE status = 1");
    }

    public int getPendingInquiryCount() throws Exception {
        return count("SELECT COUNT(*) FROM inquiry WHERE status = 1");
    }

    public int getUnrecordedOver48Count() throws Exception {
        String sql = """
            SELECT COUNT(*)
              FROM matches m
              JOIN stadium_reservations sr ON m.res_num = sr.res_num
             WHERE m.status = 2
               AND sr.res_date + 2 < SYSDATE
               AND NOT EXISTS (
                   SELECT 1
                     FROM match_results mr
                    WHERE mr.match_num = m.match_num
               )
            """;

        return count(sql);
    }

    public Map<String, Object> getStats() throws Exception {
        Map<String, Object> stats = new LinkedHashMap<>();

        int totalUsers = count("SELECT COUNT(*) FROM users");
        int activeUsers = count("SELECT COUNT(*) FROM users WHERE status = 1");
        int suspendedUsers = count("SELECT COUNT(*) FROM users WHERE status = 2");
        int deletedUsers = count("SELECT COUNT(*) FROM users WHERE status = 3");
        int todayUsers = count("SELECT COUNT(*) FROM users WHERE TRUNC(created_at) = TRUNC(SYSDATE)");

        int totalClubs = count("SELECT COUNT(*) FROM clubs");
        int activeClubs = count("SELECT COUNT(*) FROM clubs WHERE status = 1");
        int closedClubs = count("SELECT COUNT(*) FROM clubs WHERE status <> 1");

        int totalMatches = count("SELECT COUNT(*) FROM matches");
        int recruitingMatches = count("SELECT COUNT(*) FROM matches WHERE status = 1");
        int confirmedMatches = count("SELECT COUNT(*) FROM matches WHERE status = 2");
        int completedMatches = count("SELECT COUNT(*) FROM matches WHERE status = 3");
        int canceledMatches = count("SELECT COUNT(*) FROM matches WHERE status = 4");

        int totalStadiums = count("SELECT COUNT(*) FROM stadiums");
        int availableStadiums = count("SELECT COUNT(*) FROM stadiums WHERE status = 1");
        int unavailableStadiums = count("SELECT COUNT(*) FROM stadiums WHERE status <> 1");

        int totalRefs = count("SELECT COUNT(*) FROM users WHERE role = 3");
        int activeRefs = count("SELECT COUNT(*) FROM users WHERE role = 3 AND status = 1");

        stats.put("totalUsers", buildStat(
                "전체 회원",
                fmt(totalUsers),
                "+" + fmt(todayUsers),
                "today · ACTIVE " + fmt(activeUsers) + " / SUSP " + fmt(suspendedUsers) + " / DEL " + fmt(deletedUsers)
        ));

        stats.put("totalClubs", buildStat(
                "전체 클럽",
                fmt(totalClubs),
                "ACTIVE " + fmt(activeClubs),
                "CLOSED " + fmt(closedClubs)
        ));

        stats.put("totalMatches", buildStat(
                "전체 경기",
                fmt(totalMatches),
                "모집 " + fmt(recruitingMatches) + " · 확정 " + fmt(confirmedMatches),
                "완료 " + fmt(completedMatches) + " / 취소 " + fmt(canceledMatches)
        ));

        stats.put("totalStadiums", buildStat(
                "전체 구장",
                fmt(totalStadiums),
                "운영 " + fmt(availableStadiums),
                "점검/폐쇄 " + fmt(unavailableStadiums)
        ));

        stats.put("totalRefs", buildStat(
                "심판 계정",
                fmt(totalRefs),
                "ACTIVE " + fmt(activeRefs),
                "role=REF"
        ));

        stats.put("pendingInquiry", buildStat(
                "문의 대기",
                fmt(getPendingInquiryCount()),
                "답변 필요",
                "status=1"
        ));

        stats.put("pendingReport", buildStat(
                "신고 대기",
                fmt(getPendingReportCount()),
                "처리 필요",
                "status=1"
        ));

        return stats;
    }

    public List<Map<String, Object>> getNewUsers() throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Map<String, Object>> list = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();

            String sql = """
                SELECT *
                  FROM (
                        SELECT user_num, nickname, login_id, created_at
                          FROM users
                         ORDER BY created_at DESC, user_num DESC
                       )
                 WHERE ROWNUM <= 5
                """;

            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Map<String, Object> m = new HashMap<>();
                m.put("userNum", rs.getInt("user_num"));
                m.put("nickname", rs.getString("nickname"));
                m.put("loginId", rs.getString("login_id"));
                m.put("createdAt", rs.getTimestamp("created_at"));

                list.add(m);
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return list;
    }

    public List<Map<String, Object>> getRecentMatches() throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Map<String, Object>> list = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();

            String sql = """
                SELECT *
                  FROM (
                        SELECT m.match_num,
                               m.match_title,
                               s.name AS stadium_name,
                               sr.res_date,
                               m.status
                          FROM matches m
                          JOIN stadium_reservations sr ON m.res_num = sr.res_num
                          JOIN stadiums s ON sr.stadium_num = s.stadium_num
                         ORDER BY sr.res_date DESC, m.match_num DESC
                       )
                 WHERE ROWNUM <= 5
                """;

            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Map<String, Object> m = new HashMap<>();
                m.put("matchNum", rs.getInt("match_num"));
                m.put("title", rs.getString("match_title"));
                m.put("venue", rs.getString("stadium_name"));
                m.put("date", rs.getTimestamp("res_date"));
                m.put("status", matchStatusLabel(rs.getInt("status")));

                list.add(m);
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return list;
    }

    public List<Map<String, Object>> getRecentNotices() throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Map<String, Object>> list = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();

            String sql = """
                SELECT *
                  FROM (
                        SELECT notice_num, title, created_at
                          FROM notice
                         ORDER BY notice_num DESC
                       )
                 WHERE ROWNUM <= 5
                """;

            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Map<String, Object> m = new HashMap<>();
                m.put("noticeNum", rs.getInt("notice_num"));
                m.put("title", rs.getString("title"));
                m.put("date", rs.getTimestamp("created_at"));

                list.add(m);
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return list;
    }

    private int count(String sql) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;

        try {
            conn = DBUtil.getConnection();

            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                count = rs.getInt(1);
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return count;
    }

    private Map<String, Object> buildStat(String label, String value, String change, String period) {
        Map<String, Object> m = new HashMap<>();
        m.put("label", label);
        m.put("value", value);
        m.put("change", change);
        m.put("period", period);
        return m;
    }

    private String fmt(int value) {
        return NumberFormat.getInstance().format(value);
    }

    private String matchStatusLabel(int status) {
        switch (status) {
            case 1: return "모집";
            case 2: return "예정";
            case 3: return "완료";
            case 4: return "취소";
            default: return "미정";
        }
    }
}