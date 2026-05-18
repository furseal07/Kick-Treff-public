package kr.dashboard.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Locale;

import kr.dashboard.vo.RefDashBoardVO;
import kr.dashboard.vo.RefDashBoardVO.MatchItemVO;
import kr.dashboard.vo.RefDashBoardVO.StadiumItemVO;
import kr.util.DBUtil;

/**
 * 심판 메인 대시보드 DAO
 *
 * MATCHES.status:
 * 1=RECRUITING, 2=CONFIRMED, 3=COMPLETED, 4=CANCELED
 *
 * 심판 연결 기준:
 * - MATCHES.ref_num
 * - STADIUM_RESERVATIONS.ref_num
 * - STADIUMS.user_num
 */
public class RefDashBoardDAO {

    private static final RefDashBoardDAO instance = new RefDashBoardDAO();

    public static RefDashBoardDAO getInstance() {
        return instance;
    }

    private RefDashBoardDAO() {}

    public RefDashBoardVO getDashboard(long refUserNum) throws Exception {
        RefDashBoardVO dashboard = new RefDashBoardVO();

        loadRefereeInfo(refUserNum, dashboard);
        loadSummaryCounts(refUserNum, dashboard);

        dashboard.setStadiums(loadMyStadiums(refUserNum));
        dashboard.setTodayMatches(loadTodayMatches(refUserNum));
        dashboard.setPendingMatches(loadPendingMatches(refUserNum));
        dashboard.setUpcomingMatches(loadUpcomingMatches(refUserNum));
        dashboard.setCompletedMatches(loadCompletedMatches(refUserNum));

        return dashboard;
    }

    private void loadRefereeInfo(long refUserNum, RefDashBoardVO d) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT u.user_num, u.login_id, u.name, u.nickname, u.profile_image, " +
                "       (SELECT COUNT(*) " +
                "          FROM matches m " +
                "          JOIN stadium_reservations sr ON sr.res_num = m.res_num " +
                "          JOIN stadiums st ON st.stadium_num = sr.stadium_num " +
                "         WHERE (m.ref_num = u.user_num OR sr.ref_num = u.user_num OR st.user_num = u.user_num) " +
                "           AND m.status = 3) AS total_count, " +
                "       (SELECT COUNT(*) " +
                "          FROM matches m " +
                "          JOIN stadium_reservations sr ON sr.res_num = m.res_num " +
                "          JOIN stadiums st ON st.stadium_num = sr.stadium_num " +
                "         WHERE (m.ref_num = u.user_num OR sr.ref_num = u.user_num OR st.user_num = u.user_num) " +
                "           AND m.status = 3 " +
                "           AND TRUNC(sr.res_date, 'MM') = TRUNC(SYSDATE, 'MM')) AS month_count " +
                "  FROM users u " +
                " WHERE u.user_num = ? " +
                "   AND u.role = 3";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, refUserNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                d.setRefUserNum(rs.getLong("user_num"));
                d.setLoginId(rs.getString("login_id"));
                d.setName(rs.getString("name"));
                d.setNickname(rs.getString("nickname"));
                d.setProfileImage(rs.getString("profile_image"));
                d.setTotalRefereedCount(rs.getInt("total_count"));
                d.setMonthRefereedCount(rs.getInt("month_count"));
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    private void loadSummaryCounts(long refUserNum, RefDashBoardVO d) throws Exception {
        d.setStadiumCount(selectInt(
                "SELECT COUNT(*) FROM stadiums WHERE user_num = ? AND status <> 3",
                refUserNum
        ));

        d.setTodayRecordCount(countMatch(refUserNum,
                " AND m.status = 2 " +
                " AND TRUNC(sr.res_date) = TRUNC(SYSDATE) " +
                " AND NOT EXISTS (SELECT 1 FROM match_results mr WHERE mr.match_num = m.match_num) "
        ));

        d.setPendingRecordCount(countMatch(refUserNum,
                " AND m.status = 2 " +
                " AND TRUNC(sr.res_date) < TRUNC(SYSDATE) " +
                " AND TRUNC(sr.res_date) >= TRUNC(SYSDATE) - 2 " +
                " AND NOT EXISTS (SELECT 1 FROM match_results mr WHERE mr.match_num = m.match_num) "
        ));

        d.setOverdueRecordCount(countMatch(refUserNum,
                " AND m.status = 2 " +
                " AND TRUNC(sr.res_date) < TRUNC(SYSDATE) - 2 " +
                " AND NOT EXISTS (SELECT 1 FROM match_results mr WHERE mr.match_num = m.match_num) "
        ));

        d.setWeekConfirmedCount(countMatch(refUserNum,
                " AND m.status = 2 " +
                " AND TRUNC(sr.res_date) BETWEEN TRUNC(SYSDATE, 'IW') AND TRUNC(SYSDATE, 'IW') + 6 "
        ));

        d.setUpcomingCount(countMatch(refUserNum,
                " AND m.status = 2 " +
                " AND TRUNC(sr.res_date) > TRUNC(SYSDATE) "
        ));
    }

    private List<StadiumItemVO> loadMyStadiums(long refUserNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<StadiumItemVO> list = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT stadium_num, name, address, phone, status, s_type, open_time, close_time, fee " +
                "  FROM stadiums " +
                " WHERE user_num = ? " +
                "   AND status <> 3 " +
                " ORDER BY status ASC, name ASC";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, refUserNum);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                StadiumItemVO vo = new StadiumItemVO();

                vo.setStadiumNum(rs.getLong("stadium_num"));
                vo.setName(rs.getString("name"));
                vo.setAddress(rs.getString("address"));
                vo.setPhone(rs.getString("phone"));
                vo.setStatus(rs.getInt("status"));
                vo.setSportType(rs.getInt("s_type"));
                vo.setOpenTime(rs.getInt("open_time"));
                vo.setCloseTime(rs.getInt("close_time"));
                vo.setFee(rs.getInt("fee"));

                list.add(vo);
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return list;
    }

    private List<MatchItemVO> loadTodayMatches(long refUserNum) throws Exception {
        String sql =
            "SELECT * FROM ( " +
            matchBaseSelect() +
            " WHERE (m.ref_num = ? OR sr.ref_num = ? OR st.user_num = ?) " +
            "   AND m.status = 2 " +
            "   AND TRUNC(sr.res_date) = TRUNC(SYSDATE) " +
            "   AND NOT EXISTS (SELECT 1 FROM match_results mr WHERE mr.match_num = m.match_num) " +
            " ORDER BY sr.res_date ASC, sr.res_time ASC, m.match_num ASC " +
            ") WHERE ROWNUM <= 5";

        return queryMatchList(sql, refUserNum, "TODAY");
    }

    private List<MatchItemVO> loadPendingMatches(long refUserNum) throws Exception {
        String sql =
            "SELECT * FROM ( " +
            matchBaseSelect() +
            " WHERE (m.ref_num = ? OR sr.ref_num = ? OR st.user_num = ?) " +
            "   AND m.status = 2 " +
            "   AND TRUNC(sr.res_date) < TRUNC(SYSDATE) " +
            "   AND TRUNC(sr.res_date) >= TRUNC(SYSDATE) - 2 " +
            "   AND NOT EXISTS (SELECT 1 FROM match_results mr WHERE mr.match_num = m.match_num) " +
            " ORDER BY sr.res_date DESC, sr.res_time DESC, m.match_num DESC " +
            ") WHERE ROWNUM <= 5";

        return queryMatchList(sql, refUserNum, "PENDING");
    }

    private List<MatchItemVO> loadUpcomingMatches(long refUserNum) throws Exception {
        String sql =
            "SELECT * FROM ( " +
            matchBaseSelect() +
            " WHERE (m.ref_num = ? OR sr.ref_num = ? OR st.user_num = ?) " +
            "   AND m.status = 2 " +
            "   AND TRUNC(sr.res_date) > TRUNC(SYSDATE) " +
            " ORDER BY sr.res_date ASC, sr.res_time ASC, m.match_num ASC " +
            ") WHERE ROWNUM <= 6";

        return queryMatchList(sql, refUserNum, "UPCOMING");
    }

    private List<MatchItemVO> loadCompletedMatches(long refUserNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<MatchItemVO> list = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT * FROM ( " +
                "    SELECT m.match_num, m.match_title, m.status AS match_status, m.pnum, m.tier, " +
                "           st.stadium_num, st.name AS venue, st.s_type, " +
                "           sr.res_date AS match_date, sr.res_time, " +
                "           hc.name AS home_name, NVL(ac.name, '상대팀 미정') AS away_name, " +
                "           ROUND((SYSDATE - sr.res_date) * 24, 1) AS elapsed_hours, " +
                "           mr.home_score, mr.away_score " +
                "      FROM matches m " +
                "      JOIN stadium_reservations sr ON sr.res_num = m.res_num " +
                "      JOIN stadiums st ON st.stadium_num = sr.stadium_num " +
                "      JOIN clubs hc ON hc.club_num = m.home_num " +
                "      LEFT JOIN clubs ac ON ac.club_num = m.away_num " +
                "      JOIN match_results mr ON mr.match_num = m.match_num " +
                "     WHERE (m.ref_num = ? OR sr.ref_num = ? OR st.user_num = ?) " +
                "       AND m.status = 3 " +
                " ORDER BY sr.res_date DESC, sr.res_time DESC, m.match_num DESC " +
                ") WHERE ROWNUM <= 5";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, refUserNum);
            pstmt.setLong(2, refUserNum);
            pstmt.setLong(3, refUserNum);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                MatchItemVO vo = mapMatch(rs, "COMPLETED");
                vo.setScoreLabel(rs.getInt("home_score") + " : " + rs.getInt("away_score"));
                list.add(vo);
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return list;
    }

    private String matchBaseSelect() {
        return
            "    SELECT m.match_num, m.match_title, m.status AS match_status, m.pnum, m.tier, " +
            "           st.stadium_num, st.name AS venue, st.s_type, " +
            "           sr.res_date AS match_date, sr.res_time, " +
            "           hc.name AS home_name, NVL(ac.name, '상대팀 미정') AS away_name, " +
            "           ROUND((SYSDATE - sr.res_date) * 24, 1) AS elapsed_hours " +
            "      FROM matches m " +
            "      JOIN stadium_reservations sr ON sr.res_num = m.res_num " +
            "      JOIN stadiums st ON st.stadium_num = sr.stadium_num " +
            "      JOIN clubs hc ON hc.club_num = m.home_num " +
            "      LEFT JOIN clubs ac ON ac.club_num = m.away_num ";
    }

    private List<MatchItemVO> queryMatchList(String sql, long refUserNum, String viewStatus) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<MatchItemVO> list = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, refUserNum);
            pstmt.setLong(2, refUserNum);
            pstmt.setLong(3, refUserNum);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                list.add(mapMatch(rs, viewStatus));
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return list;
    }

    private MatchItemVO mapMatch(ResultSet rs, String viewStatus) throws Exception {
        MatchItemVO vo = new MatchItemVO();

        Date matchDate = rs.getDate("match_date");

        vo.setMatchNum(rs.getLong("match_num"));
        vo.setMatchTitle(rs.getString("match_title"));
        vo.setMatchDate(matchDate);
        vo.setWeekday(toWeekday(matchDate));
        vo.setTimeLabel(rs.getString("res_time"));
        vo.setHomeClubName(rs.getString("home_name"));
        vo.setAwayClubName(rs.getString("away_name"));
        vo.setVenue(rs.getString("venue"));
        vo.setStadiumNum(rs.getLong("stadium_num"));
        vo.setSportType(rs.getInt("s_type"));
        vo.setPnum(rs.getInt("pnum"));
        vo.setTier(rs.getInt("tier"));
        vo.setMatchStatus(rs.getInt("match_status"));
        vo.setViewStatus(viewStatus);
        vo.setElapsedHours(rs.getDouble("elapsed_hours"));

        return vo;
    }

    private int countMatch(long refUserNum, String conditionSql) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT COUNT(*) " +
                "  FROM matches m " +
                "  JOIN stadium_reservations sr ON sr.res_num = m.res_num " +
                "  JOIN stadiums st ON st.stadium_num = sr.stadium_num " +
                " WHERE (m.ref_num = ? OR sr.ref_num = ? OR st.user_num = ?) " +
                conditionSql;

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, refUserNum);
            pstmt.setLong(2, refUserNum);
            pstmt.setLong(3, refUserNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                count = rs.getInt(1);
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return count;
    }

    private int selectInt(String sql, long value) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;

        try {
            conn = DBUtil.getConnection();

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, value);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                count = rs.getInt(1);
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return count;
    }

    private String toWeekday(Date date) {
        if (date == null) return "";
        return new SimpleDateFormat("E", Locale.KOREAN).format(date);
    }
}