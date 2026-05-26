package kr.users.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import kr.users.vo.MyPageVO;
import kr.util.DBUtil;

public class MyPageDAO {

    private static MyPageDAO instance = new MyPageDAO();

    public static MyPageDAO getInstance() {
        return instance;
    }

    private MyPageDAO() {}

    public MyPageVO getMyPage(int userNum) throws Exception {
        MyPageVO vo = new MyPageVO();

        setDefaultValue(vo);
        loadProfile(userNum, vo);

        if (vo.getUserNum() <= 0) {
            return null;
        }

        loadSubPositions(userNum, vo);
        loadWinDrawLose(userNum, vo);
        loadGoalAssist(userNum, vo);
        loadMomCount(userNum, vo);
        loadMannerScore(userNum, vo);

        if (vo.getPlayedCount() > 0) {
            int winRate = (int)Math.round((vo.getWinCount() * 100.0) / vo.getPlayedCount());
            vo.setWinRate(winRate);
        }

        return vo;
    }

    private void setDefaultValue(MyPageVO vo) {
        vo.setNickname("KICKER");
        vo.setGenderLabel("미설정");
        vo.setRoleLabel("일반 사용자");
        vo.setStatusLabel("정상");
        vo.setTierLabel("UNRANKED");
        vo.setPrimaryPosition("미설정");
        vo.setSubPositionText("미설정");
        vo.setClubRoleLabel("-");
    }

    private void loadProfile(int userNum, MyPageVO vo) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        String sql = null;

        try {
            conn = DBUtil.getConnection();

            sql =
                "SELECT u.user_num, " +
                "       u.login_id, " +
                "       u.name, " +
                "       u.nickname, " +
                "       u.email, " +
                "       u.phone, " +
                "       u.gender, " +
                "       u.birth_date, " +
                "       u.zipcode, " +
                "       u.address_basic, " +
                "       u.address_detail, " +
                "       u.profile_image, " +
                "       u.role, " +
                "       u.status, " +
                "       u.tier_score, " +
                "       u.point_balance, " +
                "       u.created_at, " +
                "       up.position AS primary_position, " +
                "       c.club_num, " +
                "       c.name AS club_name, " +
                "       c.region AS club_region, " +
                "       c.photo AS club_photo, " +
                "       cm.role AS club_role " +
                "  FROM USERS u " +
                "  LEFT JOIN User_Position up " +
                "    ON up.user_num = u.user_num " +
                "   AND up.is_primary = 1 " +
                "  LEFT JOIN clubs_member cm " +
                "    ON cm.user_num = u.user_num " +
                "   AND cm.status = 1 " +
                "  LEFT JOIN clubs c " +
                "    ON c.club_num = cm.clubs_num " +
                "   AND c.status <> 3 " +
                " WHERE u.user_num = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                vo.setUserNum(rs.getInt("user_num"));
                vo.setLoginId(rs.getString("login_id"));
                vo.setName(rs.getString("name"));
                vo.setNickname(rs.getString("nickname"));
                vo.setEmail(rs.getString("email"));
                vo.setPhone(rs.getString("phone"));
                vo.setGender(rs.getInt("gender"));
                vo.setGenderLabel(genderToLabel(rs.getInt("gender")));
                vo.setBirthDate(rs.getDate("birth_date"));
                vo.setZipcode(rs.getString("zipcode"));
                vo.setAddressBasic(rs.getString("address_basic"));
                vo.setAddressDetail(rs.getString("address_detail"));
                vo.setProfileImage(rs.getString("profile_image"));
                vo.setRole(rs.getInt("role"));
                vo.setRoleLabel(roleToLabel(rs.getInt("role")));
                vo.setStatus(rs.getInt("status"));
                vo.setStatusLabel(statusToLabel(rs.getInt("status")));
                vo.setTierScore(rs.getInt("tier_score"));
                vo.setTierLabel(tierScoreToLabel(rs.getInt("tier_score")));
                vo.setPointBalance(rs.getInt("point_balance"));
                vo.setCreatedAt(rs.getDate("created_at"));

                int primaryPosition = rs.getInt("primary_position");
                if (!rs.wasNull()) {
                    vo.setPrimaryPosition(positionToLabel(primaryPosition));
                }

                int clubNum = rs.getInt("club_num");
                if (!rs.wasNull()) {
                	vo.setClubNum(clubNum);
                	vo.setClubName(rs.getString("club_name"));
                	vo.setClubRegion(rs.getString("club_region"));
                	vo.setClubPhoto(rs.getString("club_photo"));

                	int clubRole = rs.getInt("club_role");
                	vo.setClubRoleLabel(clubRole == 2 ? "팀장" : "팀원");
                }
            }
        }catch(Exception e) {
        	throw new Exception(e);
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    private void loadSubPositions(int userNum, MyPageVO vo) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        StringBuilder sb = new StringBuilder();
        String sql = null;

        try {
            conn = DBUtil.getConnection();

            sql = "SELECT position FROM User_Position WHERE user_num = ? AND is_primary = 2 ORDER BY position";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                if (sb.length() > 0) {
                    sb.append(", ");
                }
                sb.append(positionToLabel(rs.getInt("position")));
            }

            if (sb.length() > 0) {
                vo.setSubPositionText(sb.toString());
            }
            
        }catch(Exception e) {
        	throw new Exception(e);
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    private void loadWinDrawLose(int userNum, MyPageVO vo) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        String sql = null;

        try {
            conn = DBUtil.getConnection();

            sql =
                "SELECT COUNT(*) AS played_count, " +
                "       NVL(SUM(CASE WHEN mr.win_club = ma.club_num THEN 1 ELSE 0 END), 0) AS win_count, " +
                "       NVL(SUM(CASE WHEN mr.home_score = mr.away_score THEN 1 ELSE 0 END), 0) AS draw_count, " +
                "       NVL(SUM(CASE WHEN mr.home_score <> mr.away_score " +
                "                 AND (mr.win_club IS NULL OR mr.win_club <> ma.club_num) THEN 1 ELSE 0 END), 0) AS lose_count " +
                "  FROM match_attendance ma " +
                "  JOIN matches m ON m.match_num = ma.match_num " +
                "  JOIN match_results mr ON mr.match_num = m.match_num " +
                " WHERE ma.user_num = ? " +
                "   AND ma.status = 2 " +
                "   AND m.status = 3";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                vo.setPlayedCount(rs.getInt("played_count"));
                vo.setWinCount(rs.getInt("win_count"));
                vo.setDrawCount(rs.getInt("draw_count"));
                vo.setLoseCount(rs.getInt("lose_count"));
            }
        }catch(Exception e) {
        	throw new Exception(e);
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    private void loadGoalAssist(int userNum, MyPageVO vo) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        String sql = null;
        
        try {
            conn = DBUtil.getConnection();

            sql =
                "SELECT NVL(SUM(goal), 0) AS goal_count, " +
                "       NVL(SUM(assist), 0) AS assist_count " +
                "  FROM match_player_records " +
                " WHERE user_num = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                vo.setGoalCount(rs.getInt("goal_count"));
                vo.setAssistCount(rs.getInt("assist_count"));
            }
            
        }catch(Exception e) {
        	throw new Exception(e);
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    private void loadMomCount(int userNum, MyPageVO vo) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        String sql = null;

        try {
            conn = DBUtil.getConnection();

            sql =
                "SELECT COUNT(*) " +
                "  FROM ( " +
                "        SELECT match_num, target_user_num " +
                "          FROM ( " +
                "                SELECT v.match_num, " +
                "                       v.target_user_num, " +
                "                       ROW_NUMBER() OVER ( " +
                "                           PARTITION BY v.match_num " +
                "                           ORDER BY v.vote_count DESC, v.target_user_num ASC " +
                "                       ) AS rn " +
                "                  FROM ( " +
                "                        SELECT mv.match_num, " +
                "                               mv.target_user_num, " +
                "                               COUNT(*) AS vote_count " +
                "                          FROM mom_votes mv " +
                "                          JOIN matches m ON m.match_num = mv.match_num " +
                "                         WHERE m.status = 3 " +
                "                         GROUP BY mv.match_num, mv.target_user_num " +
                "                       ) v " +
                "               ) " +
                "         WHERE rn = 1 " +
                "           AND target_user_num = ? " +
                "       )";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                vo.setMomCount(rs.getInt(1));
            }
            
        }catch(Exception e) {
        	throw new Exception(e);
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    private void loadMannerScore(int userNum, MyPageVO vo) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        String sql = null;
        
        try {
            conn = DBUtil.getConnection();

            sql =
                "SELECT COUNT(*) " +
                "  FROM manner_votes " +
                " WHERE target_user_id = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                vo.setMannerScore(rs.getInt(1));
            }
            
        }catch(Exception e) {
        	throw new Exception(e);
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    private String genderToLabel(int gender) {
        if (gender == 1) {
            return "남성";
        }
        if (gender == 2) {
            return "여성";
        }
        return "미설정";
    }

    private String roleToLabel(int role) {
        if (role == 3) {
            return "심판";
        }
        if (role == 9) {
            return "관리자";
        }
        return "일반 사용자";
    }

    private String statusToLabel(int status) {
        if (status == 2) {
            return "정지";
        }
        if (status == 3) {
            return "탈퇴";
        }
        return "정상";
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

    private String positionToLabel(int position) {
        switch (position) {
            case 1:
                return "GK";
            case 2:
                return "DF";
            case 3:
                return "MF";
            case 4:
                return "FW";
            default:
                return "미설정";
        }
    }
}
