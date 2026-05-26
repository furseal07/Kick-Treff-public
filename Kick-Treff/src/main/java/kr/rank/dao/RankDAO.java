package kr.rank.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.rank.vo.RankVO;
import kr.util.DBUtil;

public class RankDAO {

    private static RankDAO instance = new RankDAO();

    public static RankDAO getInstance() {
        return instance;
    }

    private RankDAO() {}

    public int getPlayerRankCount(String sport, String metric, String period) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        String sql = getPlayerRankedSql(sport, metric, period)
                + " SELECT COUNT(*) FROM ranked ";

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt(1);
            }

            return 0;
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    public List<RankVO> getPlayerRanks(String sport, String metric, String period,
                                       int startRow, int endRow) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<RankVO> list = new ArrayList<RankVO>();

        String sql = getPlayerRankedSql(sport, metric, period)
                + " SELECT * "
                + " FROM ranked "
                + " WHERE rank_no BETWEEN ? AND ? "
                + " ORDER BY rank_no ";

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, startRow);
            pstmt.setInt(2, endRow);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                list.add(makePlayerRankVO(rs));
            }

            return list;
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    public RankVO getMyPlayerRank(int userNum, String sport, String metric, String period) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        String sql = getPlayerRankedSql(sport, metric, period)
                + " SELECT * "
                + " FROM ranked "
                + " WHERE user_num = ? ";

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return makePlayerRankVO(rs);
            }

            return null;
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    public int getTeamRankCount(String sport, String metric, String period) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        String sql = getTeamRankedSql(sport, metric, period)
                + " SELECT COUNT(*) FROM ranked ";

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt(1);
            }

            return 0;
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    public List<RankVO> getTeamRanks(String sport, String metric, String period,
                                     int startRow, int endRow) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<RankVO> list = new ArrayList<RankVO>();

        String sql = getTeamRankedSql(sport, metric, period)
                + " SELECT * "
                + " FROM ranked "
                + " WHERE rank_no BETWEEN ? AND ? "
                + " ORDER BY rank_no ";

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, startRow);
            pstmt.setInt(2, endRow);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                list.add(makeTeamRankVO(rs));
            }

            return list;
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    private String getPlayerRankedSql(String sport, String metric, String period) {
        String metricExpr = getPlayerMetricExpr(metric);
        String commonWhere = getCompletedMatchWhere(sport, period);

        StringBuilder sql = new StringBuilder();

        sql.append("WITH record_agg AS ( ");
        sql.append(" SELECT mpr.user_num, ");
        sql.append("        COUNT(DISTINCT mpr.match_num) AS played_count, ");
        sql.append("        NVL(SUM(mpr.goal), 0) AS goal_count, ");
        sql.append("        NVL(SUM(mpr.assist), 0) AS assist_count ");
        sql.append(" FROM match_player_records mpr ");
        sql.append(" JOIN matches m ON m.match_num = mpr.match_num ");
        sql.append(" JOIN match_results mr ON mr.match_num = m.match_num ");
        sql.append(" JOIN stadium_reservations sr ON sr.res_num = m.res_num ");
        sql.append(" JOIN stadiums s ON s.stadium_num = sr.stadium_num ");
        sql.append(" WHERE 1=1 ");
        sql.append(commonWhere);
        sql.append(" GROUP BY mpr.user_num ");

        sql.append("), mom_agg AS ( ");
        sql.append(" SELECT mv.target_user_num AS user_num, ");
        sql.append("        COUNT(*) AS mom_count ");
        sql.append(" FROM mom_votes mv ");
        sql.append(" JOIN matches m ON m.match_num = mv.match_num ");
        sql.append(" JOIN match_results mr ON mr.match_num = m.match_num ");
        sql.append(" JOIN stadium_reservations sr ON sr.res_num = m.res_num ");
        sql.append(" JOIN stadiums s ON s.stadium_num = sr.stadium_num ");
        sql.append(" WHERE 1=1 ");
        sql.append(commonWhere);
        sql.append(" GROUP BY mv.target_user_num ");

        sql.append("), manner_agg AS ( ");
        sql.append(" SELECT mv.target_user_id AS user_num, ");
        sql.append("        COUNT(*) AS manner_score ");
        sql.append(" FROM manner_votes mv ");
        sql.append(" JOIN matches m ON m.match_num = mv.match_num ");
        sql.append(" JOIN match_results mr ON mr.match_num = m.match_num ");
        sql.append(" JOIN stadium_reservations sr ON sr.res_num = m.res_num ");
        sql.append(" JOIN stadiums s ON s.stadium_num = sr.stadium_num ");
        sql.append(" WHERE 1=1 ");
        sql.append(commonWhere);
        sql.append(" GROUP BY mv.target_user_id ");

        sql.append("), member_one AS ( ");
        sql.append(" SELECT user_num, MIN(clubs_num) AS clubs_num ");
        sql.append(" FROM clubs_member ");
        sql.append(" WHERE status = 1 ");
        sql.append(" GROUP BY user_num ");

        sql.append("), score_base AS ( ");
        sql.append(" SELECT u.user_num, ");
        sql.append("        u.nickname, ");
        sql.append("        u.profile_image, ");
        sql.append("        u.tier_score, ");
        sql.append("        NVL(c.name, '무소속') AS club_name, ");
        sql.append("        NVL(ra.played_count, 0) AS played_count, ");
        sql.append("        NVL(ra.goal_count, 0) AS goal_count, ");
        sql.append("        NVL(ra.assist_count, 0) AS assist_count, ");
        sql.append("        NVL(ra.goal_count, 0) + NVL(ra.assist_count, 0) AS attack_point, ");
        sql.append("        NVL(moa.mom_count, 0) AS mom_count, ");
        sql.append("        NVL(ma.manner_score, 0) AS manner_score, ");
        sql.append("        ").append(metricExpr).append(" AS metric_value, ");
        sql.append("        CASE WHEN NVL(ra.played_count, 0) = 0 THEN 0 ");
        sql.append("             ELSE ROUND((").append(metricExpr).append(") / NVL(ra.played_count, 0), 2) ");
        sql.append("        END AS average_value ");
        sql.append(" FROM users u ");
        sql.append(" LEFT JOIN member_one cm ON cm.user_num = u.user_num ");
        sql.append(" LEFT JOIN clubs c ON c.club_num = cm.clubs_num AND c.status = 1 ");
        sql.append(" LEFT JOIN record_agg ra ON ra.user_num = u.user_num ");
        sql.append(" LEFT JOIN mom_agg moa ON moa.user_num = u.user_num ");
        sql.append(" LEFT JOIN manner_agg ma ON ma.user_num = u.user_num ");
        sql.append(" WHERE u.status = 1 ");
        sql.append("   AND u.role = 1 ");

        sql.append("), ranked AS ( ");
        sql.append(" SELECT ROW_NUMBER() OVER ( ");
        sql.append("          ORDER BY metric_value DESC, played_count DESC, user_num ASC ");
        sql.append("        ) AS rank_no, ");
        sql.append("        score_base.* ");
        sql.append(" FROM score_base ");
        sql.append(" WHERE metric_value > 0 ");
        sql.append(") ");

        return sql.toString();
    }

    private String getTeamRankedSql(String sport, String metric, String period) {
        String metricExpr = getTeamMetricExpr(metric);
        String commonWhere = getCompletedMatchWhere(sport, period);

        StringBuilder sql = new StringBuilder();

        sql.append("WITH club_match AS ( ");
        sql.append(" SELECT m.home_num AS club_num, ");
        sql.append("        1 AS played_count, ");
        sql.append("        CASE WHEN mr.win_club = m.home_num THEN 1 ELSE 0 END AS win_count, ");
        sql.append("        CASE WHEN mr.win_club IS NULL THEN 1 ELSE 0 END AS draw_count, ");
        sql.append("        CASE WHEN mr.win_club IS NOT NULL AND mr.win_club <> m.home_num THEN 1 ELSE 0 END AS lose_count, ");
        sql.append("        NVL(mr.home_score, 0) AS goal_count, ");
        sql.append("        NVL(mr.away_score, 0) AS goal_against ");
        sql.append(" FROM matches m ");
        sql.append(" JOIN match_results mr ON mr.match_num = m.match_num ");
        sql.append(" JOIN stadium_reservations sr ON sr.res_num = m.res_num ");
        sql.append(" JOIN stadiums s ON s.stadium_num = sr.stadium_num ");
        sql.append(" WHERE 1=1 ");
        sql.append(commonWhere);
        sql.append("   AND m.away_num IS NOT NULL ");

        sql.append(" UNION ALL ");

        sql.append(" SELECT m.away_num AS club_num, ");
        sql.append("        1 AS played_count, ");
        sql.append("        CASE WHEN mr.win_club = m.away_num THEN 1 ELSE 0 END AS win_count, ");
        sql.append("        CASE WHEN mr.win_club IS NULL THEN 1 ELSE 0 END AS draw_count, ");
        sql.append("        CASE WHEN mr.win_club IS NOT NULL AND mr.win_club <> m.away_num THEN 1 ELSE 0 END AS lose_count, ");
        sql.append("        NVL(mr.away_score, 0) AS goal_count, ");
        sql.append("        NVL(mr.home_score, 0) AS goal_against ");
        sql.append(" FROM matches m ");
        sql.append(" JOIN match_results mr ON mr.match_num = m.match_num ");
        sql.append(" JOIN stadium_reservations sr ON sr.res_num = m.res_num ");
        sql.append(" JOIN stadiums s ON s.stadium_num = sr.stadium_num ");
        sql.append(" WHERE 1=1 ");
        sql.append(commonWhere);
        sql.append("   AND m.away_num IS NOT NULL ");

        sql.append("), team_agg AS ( ");
        sql.append(" SELECT club_num, ");
        sql.append("        SUM(played_count) AS played_count, ");
        sql.append("        SUM(win_count) AS win_count, ");
        sql.append("        SUM(draw_count) AS draw_count, ");
        sql.append("        SUM(lose_count) AS lose_count, ");
        sql.append("        SUM(goal_count) AS goal_count, ");
        sql.append("        SUM(goal_against) AS goal_against ");
        sql.append(" FROM club_match ");
        sql.append(" GROUP BY club_num ");

        sql.append("), member_agg AS ( ");
        sql.append(" SELECT clubs_num AS club_num, COUNT(*) AS member_count ");
        sql.append(" FROM clubs_member ");
        sql.append(" WHERE status = 1 ");
        sql.append(" GROUP BY clubs_num ");

        sql.append("), score_base AS ( ");
        sql.append(" SELECT c.club_num, ");
        sql.append("        c.name AS club_name, ");
        sql.append("        c.photo AS club_photo, ");
        sql.append("        c.region, ");
        sql.append("        c.tier_score, ");
        sql.append("        NVL(ma.member_count, 0) AS member_count, ");
        sql.append("        NVL(ta.played_count, 0) AS played_count, ");
        sql.append("        NVL(ta.win_count, 0) AS win_count, ");
        sql.append("        NVL(ta.draw_count, 0) AS draw_count, ");
        sql.append("        NVL(ta.lose_count, 0) AS lose_count, ");
        sql.append("        NVL(ta.goal_count, 0) AS goal_count, ");
        sql.append("        NVL(ta.goal_against, 0) AS goal_against, ");
        sql.append("        (NVL(ta.win_count, 0) * 3 + NVL(ta.draw_count, 0)) AS team_score, ");

        sql.append("        CASE WHEN NVL(ta.played_count, 0) = 0 THEN 0 ");
        sql.append("             ELSE ROUND(NVL(ta.win_count, 0) * 100 / NVL(ta.played_count, 0), 1) ");
        sql.append("        END AS win_rate, ");

        sql.append("        CASE WHEN NVL(ta.played_count, 0) = 0 THEN 0 ");
        sql.append("             ELSE ROUND(NVL(ta.goal_count, 0) / NVL(ta.played_count, 0), 2) ");
        sql.append("        END AS avg_goal, ");

        sql.append("        ").append(metricExpr).append(" AS metric_value ");
        sql.append(" FROM clubs c ");
        sql.append(" LEFT JOIN team_agg ta ON ta.club_num = c.club_num ");
        sql.append(" LEFT JOIN member_agg ma ON ma.club_num = c.club_num ");
        sql.append(" WHERE c.status = 1 ");

        sql.append("), ranked AS ( ");
        sql.append(" SELECT ROW_NUMBER() OVER ( ");
        sql.append("          ORDER BY metric_value DESC, team_score DESC, played_count DESC, goal_count DESC, club_num ASC ");
        sql.append("        ) AS rank_no, ");
        sql.append("        score_base.* ");
        sql.append(" FROM score_base ");
        sql.append(" WHERE played_count > 0 ");
        sql.append(") ");

        return sql.toString();
    }

    private RankVO makePlayerRankVO(ResultSet rs) throws Exception {
        RankVO vo = new RankVO();

        vo.setRank(rs.getInt("rank_no"));
        vo.setUserNum(rs.getInt("user_num"));
        vo.setNickname(rs.getString("nickname"));
        vo.setProfileImage(rs.getString("profile_image"));
        vo.setClubName(rs.getString("club_name"));
        vo.setTierScore(rs.getInt("tier_score"));

        vo.setPlayedCount(rs.getInt("played_count"));
        vo.setGoalCount(rs.getInt("goal_count"));
        vo.setAssistCount(rs.getInt("assist_count"));
        vo.setAttackPoint(rs.getInt("attack_point"));
        vo.setMomCount(rs.getInt("mom_count"));
        vo.setMannerScore(rs.getInt("manner_score"));

        vo.setMetricValue(rs.getDouble("metric_value"));
        vo.setAverage(rs.getDouble("average_value"));

        return vo;
    }

    private RankVO makeTeamRankVO(ResultSet rs) throws Exception {
        RankVO vo = new RankVO();

        vo.setRank(rs.getInt("rank_no"));
        vo.setClubNum(rs.getInt("club_num"));
        vo.setClubName(rs.getString("club_name"));
        vo.setClubPhoto(rs.getString("club_photo"));
        vo.setRegion(rs.getString("region"));
        vo.setTierScore(rs.getInt("tier_score"));
        vo.setMemberCount(rs.getInt("member_count"));

        vo.setPlayedCount(rs.getInt("played_count"));
        vo.setWinCount(rs.getInt("win_count"));
        vo.setDrawCount(rs.getInt("draw_count"));
        vo.setLoseCount(rs.getInt("lose_count"));
        vo.setGoalCount(rs.getInt("goal_count"));
        vo.setGoalAgainst(rs.getInt("goal_against"));
        vo.setTeamScore(rs.getInt("team_score"));
        vo.setWinRate(rs.getDouble("win_rate"));
        vo.setAvgGoal(rs.getDouble("avg_goal"));
        vo.setMetricValue(rs.getDouble("metric_value"));

        return vo;
    }

    private String getCompletedMatchWhere(String sport, String period) {
        StringBuilder sb = new StringBuilder();

        // 경기 완료 상태
        sb.append(" AND m.status = 3 ");

        // 종목 필터: s_type 1=축구, 2=풋살
        if ("soccer".equals(sport)) {
            sb.append(" AND s.s_type = 1 ");
        } else if ("futsal".equals(sport)) {
            sb.append(" AND s.s_type = 2 ");
        }

        // 기간 필터
        if ("year".equals(period)) {
            sb.append(" AND sr.res_date >= TRUNC(SYSDATE, 'YYYY') ");
        } else if ("quarter".equals(period)) {
            sb.append(" AND sr.res_date >= TRUNC(SYSDATE, 'Q') ");
        }

        return sb.toString();
    }

    private String getPlayerMetricExpr(String metric) {
        if ("assist".equals(metric)) {
            return "NVL(ra.assist_count, 0)";
        }

        if ("point".equals(metric)) {
            return "NVL(ra.goal_count, 0) + NVL(ra.assist_count, 0)";
        }

        if ("manner".equals(metric)) {
            return "NVL(ma.manner_score, 0)";
        }

        if ("mom".equals(metric)) {
            return "NVL(moa.mom_count, 0)";
        }

        return "NVL(ra.goal_count, 0)";
    }

    private String getTeamMetricExpr(String metric) {
        if ("winRate".equals(metric)) {
            return "CASE WHEN NVL(ta.played_count, 0) = 0 THEN 0 ELSE ROUND(NVL(ta.win_count, 0) * 100 / NVL(ta.played_count, 0), 1) END";
        }

        if ("goal".equals(metric)) {
            return "NVL(ta.goal_count, 0)";
        }

        if ("avgGoal".equals(metric)) {
            return "CASE WHEN NVL(ta.played_count, 0) = 0 THEN 0 ELSE ROUND(NVL(ta.goal_count, 0) / NVL(ta.played_count, 0), 2) END";
        }

        if ("played".equals(metric)) {
            return "NVL(ta.played_count, 0)";
        }

        return "NVL(ta.win_count, 0) * 3 + NVL(ta.draw_count, 0)";
    }
}