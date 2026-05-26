package kr.users.stats.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.users.stats.vo.MyMatchHistoryVO;
import kr.users.stats.vo.MyStatsVO;
import kr.util.DBUtil;

/**
 * 사용자 마이페이지 - 개인 상세 스탯 DAO
 *
 * 현재 프로젝트 실제 스키마 기준:
 * - User_Position
 * - clubs_member.clubs_num
 * - match_attendance.status: 2 = 참석
 * - matches.status: 3 = 경기 완료
 */
public class MyStatsDAO {

    private static final MyStatsDAO instance = new MyStatsDAO();

    public static MyStatsDAO getInstance() {
        return instance;
    }

    private MyStatsDAO() {}

    public MyStatsVO getMyStats(int userNum) throws Exception {
        MyStatsVO vo = loadBasic(userNum);

        if (vo == null) {
            return null;
        }

        loadWinDrawLose(userNum, vo);
        loadRecordSummary(userNum, vo);
        loadMomCount(userNum, vo);
        loadMannerScore(userNum, vo);

        vo.setAttackPoint(vo.getGoalCount() + vo.getAssistCount());

        if (vo.getPlayedCount() > 0) {
            vo.setWinRate(Math.round((vo.getWinCount() * 1000.0) / vo.getPlayedCount()) / 10.0);
            vo.setAvgGoal(Math.round((vo.getGoalCount() * 100.0) / vo.getPlayedCount()) / 100.0);
            vo.setAvgAssist(Math.round((vo.getAssistCount() * 100.0) / vo.getPlayedCount()) / 100.0);
            vo.setAvgAttackPoint(Math.round((vo.getAttackPoint() * 100.0) / vo.getPlayedCount()) / 100.0);
        }

        return vo;
    }

    public int getHistoryCount(int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql = ""
                + "SELECT COUNT(*) "
                + "  FROM match_attendance ma "
                + "  JOIN matches m ON m.match_num = ma.match_num "
                + "  JOIN match_results mr ON mr.match_num = m.match_num "
                + " WHERE ma.user_num = ? "
                + "   AND ma.status = 2 "
                + "   AND m.status = 3";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            return rs.next() ? rs.getInt(1) : 0;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    public List<MyMatchHistoryVO> getHistoryList(int userNum, int startRow, int endRow) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<MyMatchHistoryVO> list = new ArrayList<MyMatchHistoryVO>();

        try {
            conn = DBUtil.getConnection();

            String sql = ""
                + "SELECT * FROM ( "
                + "    SELECT inner_history.*, ROWNUM rnum "
                + "      FROM ( "
                + "            SELECT m.match_num, "
                + "                   m.match_title, "
                + "                   sr.res_date, "
                + "                   sr.res_time, "
                + "                   s.name AS stadium_name, "
                + "                   s.s_type, "
                + "                   h.club_num AS home_club_num, "
                + "                   h.name AS home_club_name, "
                + "                   a.club_num AS away_club_num, "
                + "                   NVL(a.name, '상대 미정') AS away_club_name, "
                + "                   ma.club_num AS my_club_num, "
                + "                   CASE WHEN ma.club_num = m.home_num THEN NVL(a.name, '상대 미정') "
                + "                        ELSE h.name END AS opponent_club_name, "
                + "                   mr.home_score, "
                + "                   mr.away_score, "
                + "                   CASE "
                + "                     WHEN mr.home_score = mr.away_score THEN 'DRAW' "
                + "                     WHEN NVL(mr.win_club, CASE WHEN mr.home_score > mr.away_score THEN m.home_num ELSE m.away_num END) = ma.club_num THEN 'WIN' "
                + "                     ELSE 'LOSE' "
                + "                   END AS result_code, "
                + "                   NVL(mpr.goal, 0) AS my_goal, "
                + "                   NVL(mpr.assist, 0) AS my_assist, "
                + "                   NVL(mpr.yellow_cards, 0) AS yellow_cards, "
                + "                   NVL(mpr.red_cards, 0) AS red_cards, "
                + "                   CASE WHEN mom.target_user_num IS NULL THEN 0 ELSE 1 END AS mom_yn "
                + "              FROM match_attendance ma "
                + "              JOIN matches m ON m.match_num = ma.match_num "
                + "              JOIN stadium_reservations sr ON sr.res_num = m.res_num "
                + "              JOIN stadiums s ON s.stadium_num = sr.stadium_num "
                + "              JOIN clubs h ON h.club_num = m.home_num "
                + "              LEFT JOIN clubs a ON a.club_num = m.away_num "
                + "              JOIN match_results mr ON mr.match_num = m.match_num "
                + "              LEFT JOIN match_player_records mpr "
                + "                ON mpr.match_num = m.match_num "
                + "               AND mpr.user_num = ma.user_num "
                + "              LEFT JOIN ( "
                + "                    SELECT match_num, target_user_num "
                + "                      FROM ( "
                + "                            SELECT v.match_num, "
                + "                                   v.target_user_num, "
                + "                                   ROW_NUMBER() OVER ( "
                + "                                       PARTITION BY v.match_num "
                + "                                       ORDER BY v.vote_count DESC, v.target_user_num ASC "
                + "                                   ) AS rn "
                + "                              FROM ( "
                + "                                    SELECT mv.match_num, "
                + "                                           mv.target_user_num, "
                + "                                           COUNT(*) AS vote_count "
                + "                                      FROM mom_votes mv "
                + "                                      JOIN matches mm ON mm.match_num = mv.match_num "
                + "                                     WHERE mm.status = 3 "
                + "                                     GROUP BY mv.match_num, mv.target_user_num "
                + "                                   ) v "
                + "                           ) "
                + "                     WHERE rn = 1 "
                + "              ) mom ON mom.match_num = m.match_num "
                + "                   AND mom.target_user_num = ma.user_num "
                + "             WHERE ma.user_num = ? "
                + "               AND ma.status = 2 "
                + "               AND m.status = 3 "
                + "             ORDER BY sr.res_date DESC, sr.res_time DESC, m.match_num DESC "
                + "      ) inner_history "
                + "     WHERE ROWNUM <= ? "
                + ") "
                + "WHERE rnum >= ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            pstmt.setInt(2, endRow);
            pstmt.setInt(3, startRow);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                list.add(mapHistory(rs));
            }

            return list;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    private MyStatsVO loadBasic(int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql = ""
                + "SELECT u.user_num, "
                + "       u.login_id, "
                + "       u.nickname, "
                + "       u.profile_image, "
                + "       u.role, "
                + "       u.status, "
                + "       NVL(u.tier_score, 0) AS tier_score, "
                + "       NVL(pos.primary_position_label, '미설정') AS primary_position, "
                + "       NVL(pos.sub_positions, '미설정') AS sub_positions, "
                + "       c.club_num, "
                + "       c.name AS club_name "
                + "  FROM USERS u "
                + "  LEFT JOIN ( "
                + "        SELECT user_num, "
                + "               MAX(CASE WHEN is_primary = 1 THEN "
                + "                   CASE position WHEN 1 THEN 'GK' WHEN 2 THEN 'DF' WHEN 3 THEN 'MF' WHEN 4 THEN 'FW' END "
                + "               END) AS primary_position_label, "
                + "               LISTAGG( "
                + "                   CASE WHEN is_primary = 2 THEN "
                + "                       CASE position WHEN 1 THEN 'GK' WHEN 2 THEN 'DF' WHEN 3 THEN 'MF' WHEN 4 THEN 'FW' END "
                + "                   END, ', ' "
                + "               ) WITHIN GROUP (ORDER BY position) AS sub_positions "
                + "          FROM User_Position "
                + "         GROUP BY user_num "
                + "  ) pos ON pos.user_num = u.user_num "
                + "  LEFT JOIN ( "
                + "        SELECT user_num, MIN(clubs_num) AS clubs_num "
                + "          FROM clubs_member "
                + "         WHERE status = 1 "
                + "         GROUP BY user_num "
                + "  ) cm ON cm.user_num = u.user_num "
                + "  LEFT JOIN clubs c "
                + "    ON c.club_num = cm.clubs_num "
                + "   AND c.status = 1 "
                + " WHERE u.user_num = ? "
                + "   AND u.status = 1";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            if (!rs.next()) {
                return null;
            }

            MyStatsVO vo = new MyStatsVO();
            vo.setUserNum(rs.getInt("user_num"));
            vo.setLoginId(rs.getString("login_id"));
            vo.setNickname(rs.getString("nickname"));
            vo.setProfileImage(rs.getString("profile_image"));
            vo.setRole(rs.getInt("role"));
            vo.setStatus(rs.getInt("status"));
            vo.setTierScore(rs.getInt("tier_score"));
            vo.setTierLabel(tierScoreToLabel(vo.getTierScore()));
            vo.setTierClassName("tier-" + vo.getTierLabel().toLowerCase());
            vo.setPrimaryPosition(rs.getString("primary_position"));
            vo.setSubPositionText(rs.getString("sub_positions"));

            int clubNum = rs.getInt("club_num");
            if (!rs.wasNull()) {
                vo.setClubNum(clubNum);
                vo.setClubName(rs.getString("club_name"));
            }

            return vo;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    private void loadWinDrawLose(int userNum, MyStatsVO vo) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql = ""
                + "SELECT COUNT(*) AS played_count, "
                + "       NVL(SUM(CASE "
                + "             WHEN mr.home_score <> mr.away_score "
                + "              AND NVL(mr.win_club, CASE WHEN mr.home_score > mr.away_score THEN m.home_num ELSE m.away_num END) = ma.club_num "
                + "             THEN 1 ELSE 0 END), 0) AS win_count, "
                + "       NVL(SUM(CASE WHEN mr.home_score = mr.away_score THEN 1 ELSE 0 END), 0) AS draw_count, "
                + "       NVL(SUM(CASE "
                + "             WHEN mr.home_score <> mr.away_score "
                + "              AND NVL(mr.win_club, CASE WHEN mr.home_score > mr.away_score THEN m.home_num ELSE m.away_num END) <> ma.club_num "
                + "             THEN 1 ELSE 0 END), 0) AS lose_count "
                + "  FROM match_attendance ma "
                + "  JOIN matches m ON m.match_num = ma.match_num "
                + "  JOIN match_results mr ON mr.match_num = m.match_num "
                + " WHERE ma.user_num = ? "
                + "   AND ma.status = 2 "
                + "   AND m.status = 3";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                vo.setPlayedCount(rs.getInt("played_count"));
                vo.setWinCount(rs.getInt("win_count"));
                vo.setDrawCount(rs.getInt("draw_count"));
                vo.setLoseCount(rs.getInt("lose_count"));
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    private void loadRecordSummary(int userNum, MyStatsVO vo) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql = ""
                + "SELECT NVL(SUM(mpr.goal), 0) AS goal_count, "
                + "       NVL(SUM(mpr.assist), 0) AS assist_count, "
                + "       NVL(SUM(mpr.yellow_cards), 0) AS yellow_cards, "
                + "       NVL(SUM(mpr.red_cards), 0) AS red_cards "
                + "  FROM match_player_records mpr "
                + "  JOIN matches m ON m.match_num = mpr.match_num "
                + " WHERE mpr.user_num = ? "
                + "   AND m.status = 3";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                vo.setGoalCount(rs.getInt("goal_count"));
                vo.setAssistCount(rs.getInt("assist_count"));
                vo.setYellowCards(rs.getInt("yellow_cards"));
                vo.setRedCards(rs.getInt("red_cards"));
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    private void loadMomCount(int userNum, MyStatsVO vo) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql = ""
                + "SELECT COUNT(*) "
                + "  FROM ( "
                + "        SELECT match_num, target_user_num "
                + "          FROM ( "
                + "                SELECT v.match_num, "
                + "                       v.target_user_num, "
                + "                       ROW_NUMBER() OVER ( "
                + "                           PARTITION BY v.match_num "
                + "                           ORDER BY v.vote_count DESC, v.target_user_num ASC "
                + "                       ) AS rn "
                + "                  FROM ( "
                + "                        SELECT mv.match_num, "
                + "                               mv.target_user_num, "
                + "                               COUNT(*) AS vote_count "
                + "                          FROM mom_votes mv "
                + "                          JOIN matches m ON m.match_num = mv.match_num "
                + "                         WHERE m.status = 3 "
                + "                         GROUP BY mv.match_num, mv.target_user_num "
                + "                       ) v "
                + "               ) "
                + "         WHERE rn = 1 "
                + "           AND target_user_num = ? "
                + "       )";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                vo.setMomCount(rs.getInt(1));
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    private void loadMannerScore(int userNum, MyStatsVO vo) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql = ""
                + "SELECT COUNT(*) "
                + "  FROM manner_votes mv "
                + "  JOIN matches m ON m.match_num = mv.match_num "
                + " WHERE mv.target_user_id = ? "
                + "   AND m.status = 3";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                vo.setMannerScore(rs.getInt(1));
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    private MyMatchHistoryVO mapHistory(ResultSet rs) throws Exception {
        MyMatchHistoryVO vo = new MyMatchHistoryVO();

        vo.setMatchNum(rs.getInt("match_num"));
        vo.setMatchTitle(rs.getString("match_title"));
        vo.setMatchDate(rs.getDate("res_date"));
        vo.setResTime(rs.getString("res_time"));
        vo.setStadiumName(rs.getString("stadium_name"));
        vo.setSportType(rs.getInt("s_type"));
        vo.setSportLabel(sportToLabel(rs.getInt("s_type")));

        vo.setHomeClubNum(rs.getInt("home_club_num"));
        vo.setHomeClubName(rs.getString("home_club_name"));

        int awayClubNum = rs.getInt("away_club_num");
        if (!rs.wasNull()) {
            vo.setAwayClubNum(awayClubNum);
        }
        vo.setAwayClubName(rs.getString("away_club_name"));

        vo.setMyClubNum(rs.getInt("my_club_num"));
        vo.setOpponentClubName(rs.getString("opponent_club_name"));
        vo.setHomeScore(rs.getInt("home_score"));
        vo.setAwayScore(rs.getInt("away_score"));
        vo.setScoreLabel(vo.getHomeScore() + " : " + vo.getAwayScore());

        String resultCode = rs.getString("result_code");
        vo.setResultCode(resultCode);
        vo.setResultLabel(resultToLabel(resultCode));

        vo.setGoal(rs.getInt("my_goal"));
        vo.setAssist(rs.getInt("my_assist"));
        vo.setAttackPoint(vo.getGoal() + vo.getAssist());
        vo.setYellowCards(rs.getInt("yellow_cards"));
        vo.setRedCards(rs.getInt("red_cards"));
        vo.setMom(rs.getInt("mom_yn") == 1);

        return vo;
    }

    private String sportToLabel(int sportType) {
        if (sportType == 2) {
            return "풋살";
        }
        return "축구";
    }

    private String resultToLabel(String resultCode) {
        if ("WIN".equals(resultCode)) {
            return "승";
        }
        if ("DRAW".equals(resultCode)) {
            return "무";
        }
        return "패";
    }

    private String tierScoreToLabel(int score) {
        if (score >= 300) {
            return "DIAMOND";
        }
        if (score >= 100) {
            return "PLATINUM";
        }
        if (score >= 16) {
            return "GOLD";
        }
        if (score >= 6) {
            return "SILVER";
        }
        if (score >= 1) {
            return "BRONZE";
        }
        return "UNRANKED";
    }
}