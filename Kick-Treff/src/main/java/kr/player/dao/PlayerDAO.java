package kr.player.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.player.vo.PlayerDetailVO;
import kr.player.vo.PlayerListVO;
import kr.player.vo.PlayerSearchConditionVO;
import kr.player.vo.PlayerSummaryVO;
import kr.util.DBUtil;

/**
 * 사용자 대시보드 - 선수 찾기 DAO
 *
 * 현재 프로젝트 DB 명칭 기준:
 * - USERS
 * - User_Position
 * - clubs_member
 * - clubs
 * - match_player_records
 * - mom_votes
 * - manner_votes
 *
 * 주의:
 * 테이블 설계서에는 USERS_POSITIONS, CLUBS_MEMBERS처럼 적혀 있지만,
 * 현재 프로젝트 DAO들(MyPageDAO, DashBoardDAO, ClubDAO)은
 * User_Position, clubs_member, clubs_num 기준으로 작성되어 있다.
 */
public class PlayerDAO {

    private static final PlayerDAO instance = new PlayerDAO();

    public static PlayerDAO getInstance() {
        return instance;
    }

    private PlayerDAO() {}

    /**
     * 선수 찾기 접근 가능 사용자 확인
     *
     * 허용:
     * - ACTIVE 회원
     * - 일반 회원/클럽장
     *
     * 제외:
     * - 심판 role = 3
     * - 관리자 role = 9
     * - 정지/탈퇴 회원
     */
    public boolean isPlayerFindAllowedUser(int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql = ""
                + "SELECT COUNT(*) "
                + "FROM USERS "
                + "WHERE user_num = ? "
                + "AND status = 1 "
                + "AND role NOT IN (3, 9)";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);

            rs = pstmt.executeQuery();

            return rs.next() && rs.getInt(1) > 0;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 선수 찾기 상단 요약 정보
     *
     * - 전체 선수 수
     * - 소속 선수 수
     * - 무소속 선수 수
     * - 팀장 수
     * - 포지션별 선수 수
     */
    public PlayerSummaryVO getSummary(int loginUserNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        PlayerSummaryVO summary = new PlayerSummaryVO();

        try {
            conn = DBUtil.getConnection();

            String sql = ""
                + "SELECT COUNT(*) AS total_player_count, "
                + "       NVL(SUM(CASE WHEN c.club_num IS NOT NULL THEN 1 ELSE 0 END), 0) AS club_player_count, "
                + "       NVL(SUM(CASE WHEN c.club_num IS NULL THEN 1 ELSE 0 END), 0) AS free_player_count, "
                + "       NVL(SUM(CASE WHEN cm.role = 2 THEN 1 ELSE 0 END), 0) AS leader_count, "
                + "       NVL(SUM(NVL(pos.has_gk, 0)), 0) AS gk_count, "
                + "       NVL(SUM(NVL(pos.has_df, 0)), 0) AS df_count, "
                + "       NVL(SUM(NVL(pos.has_mf, 0)), 0) AS mf_count, "
                + "       NVL(SUM(NVL(pos.has_fw, 0)), 0) AS fw_count "
                + "FROM USERS u "
                + "LEFT JOIN ( "
                + "      SELECT user_num, "
                + "             MAX(CASE WHEN position = 1 THEN 1 ELSE 0 END) AS has_gk, "
                + "             MAX(CASE WHEN position = 2 THEN 1 ELSE 0 END) AS has_df, "
                + "             MAX(CASE WHEN position = 3 THEN 1 ELSE 0 END) AS has_mf, "
                + "             MAX(CASE WHEN position = 4 THEN 1 ELSE 0 END) AS has_fw "
                + "      FROM User_Position "
                + "      GROUP BY user_num "
                + ") pos ON pos.user_num = u.user_num "
                + "LEFT JOIN ( "
                + "      SELECT user_num, "
                + "             MIN(clubs_num) AS clubs_num, "
                + "             MAX(role) AS role "
                + "      FROM clubs_member "
                + "      WHERE status = 1 "
                + "      GROUP BY user_num "
                + ") cm ON cm.user_num = u.user_num "
                + "LEFT JOIN clubs c "
                + "  ON c.club_num = cm.clubs_num "
                + " AND c.status = 1 "
                + "WHERE u.status = 1 "
                + "AND u.role NOT IN (3, 9) "
                + "AND u.user_num <> ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, loginUserNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                summary.setTotalPlayerCount(rs.getInt("total_player_count"));
                summary.setClubPlayerCount(rs.getInt("club_player_count"));
                summary.setFreePlayerCount(rs.getInt("free_player_count"));
                summary.setLeaderCount(rs.getInt("leader_count"));

                summary.setGkCount(rs.getInt("gk_count"));
                summary.setDfCount(rs.getInt("df_count"));
                summary.setMfCount(rs.getInt("mf_count"));
                summary.setFwCount(rs.getInt("fw_count"));
            }

            return summary;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 선수 목록 총 개수
     */
    public int getPlayerCount(PlayerSearchConditionVO condition) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();

            sql.append("SELECT COUNT(*) ");
            sql.append(buildPlayerBaseSql());
            appendWhere(sql, condition);

            pstmt = conn.prepareStatement(sql.toString());

            int index = bindBaseParams(pstmt, 1, condition);
            bindWhereParams(pstmt, index, condition);

            rs = pstmt.executeQuery();

            return rs.next() ? rs.getInt(1) : 0;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 선수 목록 조회
     *
     * 기본 조건:
     * - 로그인 사용자 본인 제외
     * - ACTIVE 회원만
     * - 심판/관리자 제외
     *
     * 검색:
     * - 닉네임
     * - 아이디
     * - 클럽명
     *
     * 필터:
     * - 포지션
     * - 티어
     * - 소속 여부
     *
     * 정렬:
     * - latest : 가입일 최신순
     * - name   : 닉네임순
     * - tier   : 티어 점수순
     * - goal   : 골 많은 순
     */
    public List<PlayerListVO> getPlayerList(PlayerSearchConditionVO condition) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        List<PlayerListVO> list = new ArrayList<PlayerListVO>();

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();

            sql.append("SELECT * FROM ( ");
            sql.append("    SELECT inner_player.*, ROWNUM rnum FROM ( ");
            sql.append("        SELECT u.user_num, ");
            sql.append("               u.login_id, ");
            sql.append("               u.nickname, ");
            sql.append("               u.profile_image, ");
            sql.append("               u.role, ");
            sql.append("               u.status, ");
            sql.append("               NVL(pos.primary_position_label, '미설정') AS primary_position, ");
            sql.append("               pos.sub_positions, ");
            sql.append("               NVL(u.tier_score, 0) AS tier_score, ");
            sql.append("               ").append(getTierLabelSql()).append(" AS tier_label, ");
            sql.append("               ").append(getTierClassSql()).append(" AS tier_class_name, ");
            sql.append("               c.club_num, ");
            sql.append("               c.name AS club_name, ");
            sql.append("               c.photo AS club_photo, ");
            sql.append("               cm.role AS club_role, ");
            sql.append("               cm.created_at AS club_joined_at, ");
            sql.append("               TO_CHAR(cm.created_at, 'YYYY.MM.DD') AS club_joined_label, ");
            sql.append("               NVL(stat.match_count, 0) AS match_count, ");
            sql.append("               NVL(stat.goal_count, 0) AS goal_count, ");
            sql.append("               NVL(stat.assist_count, 0) AS assist_count, ");
            sql.append("               NVL(mom.mom_count, 0) AS mom_count, ");
            sql.append("               NVL(manner.manner_score, 0) AS manner_score, ");
            sql.append("               TO_CHAR(u.created_at, 'YYYY.MM.DD') AS created_at_label, ");
            sql.append("               TO_CHAR(u.last_login_at, 'MM/DD HH24:MI') AS last_login_label ");

            sql.append(buildPlayerBaseSql());
            appendWhere(sql, condition);
            sql.append(buildOrderBy(condition.getSort()));

            sql.append("    ) inner_player ");
            sql.append("    WHERE ROWNUM <= ? ");
            sql.append(") ");
            sql.append("WHERE rnum >= ?");

            pstmt = conn.prepareStatement(sql.toString());

            int index = bindBaseParams(pstmt, 1, condition);
            index = bindWhereParams(pstmt, index, condition);

            pstmt.setInt(index++, condition.getEndRow());
            pstmt.setInt(index, condition.getStartRow());

            rs = pstmt.executeQuery();

            while (rs.next()) {
                list.add(mapPlayer(rs));
            }

            return list;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }
    
    /**
     * 선수 상세 조회
     *
     * 상세 화면에서 사용할 선수 기본 정보, 포지션, 소속 클럽, 누적 스탯을 조회한다.
     *
     * 조건:
     * - ACTIVE 회원만
     * - 심판/관리자 제외
     */
    public PlayerDetailVO getPlayerDetail(int targetUserNum, int loginUserNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();

            sql.append("SELECT u.user_num, ");
            sql.append("       u.login_id, ");
            sql.append("       u.nickname, ");
            sql.append("       u.profile_image, ");
            sql.append("       u.role, ");
            sql.append("       u.status, ");
            sql.append("       NVL(pos.primary_position_label, '미설정') AS primary_position, ");
            sql.append("       pos.sub_positions, ");
            sql.append("       NVL(u.tier_score, 0) AS tier_score, ");
            sql.append("       ").append(getTierLabelSql()).append(" AS tier_label, ");
            sql.append("       ").append(getTierClassSql()).append(" AS tier_class_name, ");
            sql.append("       c.club_num, ");
            sql.append("       c.name AS club_name, ");
            sql.append("       c.photo AS club_photo, ");
            sql.append("       cm.role AS club_role, ");
            sql.append("       cm.created_at AS club_joined_at, ");
            sql.append("       TO_CHAR(cm.created_at, 'YYYY.MM.DD') AS club_joined_label, ");
            sql.append("       NVL(stat.match_count, 0) AS match_count, ");
            sql.append("       NVL(stat.goal_count, 0) AS goal_count, ");
            sql.append("       NVL(stat.assist_count, 0) AS assist_count, ");
            sql.append("       NVL(mom.mom_count, 0) AS mom_count, ");
            sql.append("       NVL(manner.manner_score, 0) AS manner_score, ");
            sql.append("       TO_CHAR(u.created_at, 'YYYY.MM.DD') AS created_at_label, ");
            sql.append("       TO_CHAR(u.last_login_at, 'MM/DD HH24:MI') AS last_login_label ");
            sql.append("FROM USERS u ");

            /*
             * 포지션 집계
             *
             * position:
             * 1 = GK
             * 2 = DF
             * 3 = MF
             * 4 = FW
             *
             * is_primary:
             * 1 = 주 포지션
             * 2 = 부 포지션
             */
            sql.append("LEFT JOIN ( ");
            sql.append("      SELECT user_num, ");
            sql.append("             MAX(CASE WHEN is_primary = 1 THEN ");
            sql.append("                 CASE position ");
            sql.append("                     WHEN 1 THEN 'GK' ");
            sql.append("                     WHEN 2 THEN 'DF' ");
            sql.append("                     WHEN 3 THEN 'MF' ");
            sql.append("                     WHEN 4 THEN 'FW' ");
            sql.append("                 END ");
            sql.append("             END) AS primary_position_label, ");
            sql.append("             LISTAGG( ");
            sql.append("                 CASE WHEN is_primary = 2 THEN ");
            sql.append("                     CASE position ");
            sql.append("                         WHEN 1 THEN 'GK' ");
            sql.append("                         WHEN 2 THEN 'DF' ");
            sql.append("                         WHEN 3 THEN 'MF' ");
            sql.append("                         WHEN 4 THEN 'FW' ");
            sql.append("                     END ");
            sql.append("                 END, ', ' ");
            sql.append("             ) WITHIN GROUP (ORDER BY position) AS sub_positions ");
            sql.append("      FROM User_Position ");
            sql.append("      GROUP BY user_num ");
            sql.append(") pos ON pos.user_num = u.user_num ");

            /*
             * 현재 소속 클럽
             */
            sql.append("LEFT JOIN ( ");
            sql.append("      SELECT user_num, ");
            sql.append("             MIN(clubs_num) AS clubs_num, ");
            sql.append("             MAX(role) AS role, ");
            sql.append("             MIN(created_at) AS created_at ");
            sql.append("      FROM clubs_member ");
            sql.append("      WHERE status = 1 ");
            sql.append("      GROUP BY user_num ");
            sql.append(") cm ON cm.user_num = u.user_num ");

            sql.append("LEFT JOIN clubs c ");
            sql.append("  ON c.club_num = cm.clubs_num ");
            sql.append(" AND c.status = 1 ");

            /*
             * 선수 누적 경기 스탯
             */
            sql.append("LEFT JOIN ( ");
            sql.append("      SELECT user_num, ");
            sql.append("             COUNT(DISTINCT match_num) AS match_count, ");
            sql.append("             NVL(SUM(goal), 0) AS goal_count, ");
            sql.append("             NVL(SUM(assist), 0) AS assist_count ");
            sql.append("      FROM match_player_records ");
            sql.append("      GROUP BY user_num ");
            sql.append(") stat ON stat.user_num = u.user_num ");

            /*
             * MOM 득표 수
             */
            sql.append("LEFT JOIN ( ");
            sql.append("      SELECT target_user_num AS user_num, ");
            sql.append("             COUNT(*) AS mom_count ");
            sql.append("      FROM mom_votes ");
            sql.append("      GROUP BY target_user_num ");
            sql.append(") mom ON mom.user_num = u.user_num ");

            /*
             * 매너 점수
             */
            sql.append("LEFT JOIN ( ");
            sql.append("      SELECT target_user_id AS user_num, ");
            sql.append("             COUNT(*) AS manner_score ");
            sql.append("      FROM manner_votes ");
            sql.append("      GROUP BY target_user_id ");
            sql.append(") manner ON manner.user_num = u.user_num ");

            sql.append("WHERE u.user_num = ? ");
            sql.append("AND u.status = 1 ");
            sql.append("AND u.role NOT IN (3, 9) ");

            pstmt = conn.prepareStatement(sql.toString());
            pstmt.setInt(1, targetUserNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return mapPlayerDetail(rs, loginUserNum);
            }

            return null;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }
    

    /**
     * 선수 목록 공통 FROM/JOIN/기본 WHERE
     */
    private String buildPlayerBaseSql() {
        StringBuilder sql = new StringBuilder();

        sql.append("FROM USERS u ");

        /*
         * 포지션 집계
         *
         * position:
         * 1 = GK
         * 2 = DF
         * 3 = MF
         * 4 = FW
         *
         * is_primary:
         * 1 = 주 포지션
         * 2 = 부 포지션
         */
        sql.append("LEFT JOIN ( ");
        sql.append("      SELECT user_num, ");
        sql.append("             MAX(CASE WHEN is_primary = 1 THEN ");
        sql.append("                 CASE position ");
        sql.append("                     WHEN 1 THEN 'GK' ");
        sql.append("                     WHEN 2 THEN 'DF' ");
        sql.append("                     WHEN 3 THEN 'MF' ");
        sql.append("                     WHEN 4 THEN 'FW' ");
        sql.append("                 END ");
        sql.append("             END) AS primary_position_label, ");
        sql.append("             LISTAGG( ");
        sql.append("                 CASE WHEN is_primary = 2 THEN ");
        sql.append("                     CASE position ");
        sql.append("                         WHEN 1 THEN 'GK' ");
        sql.append("                         WHEN 2 THEN 'DF' ");
        sql.append("                         WHEN 3 THEN 'MF' ");
        sql.append("                         WHEN 4 THEN 'FW' ");
        sql.append("                     END ");
        sql.append("                 END, ', ' ");
        sql.append("             ) WITHIN GROUP (ORDER BY position) AS sub_positions, ");
        sql.append("             MAX(CASE WHEN position = 1 THEN 1 ELSE 0 END) AS has_gk, ");
        sql.append("             MAX(CASE WHEN position = 2 THEN 1 ELSE 0 END) AS has_df, ");
        sql.append("             MAX(CASE WHEN position = 3 THEN 1 ELSE 0 END) AS has_mf, ");
        sql.append("             MAX(CASE WHEN position = 4 THEN 1 ELSE 0 END) AS has_fw ");
        sql.append("      FROM User_Position ");
        sql.append("      GROUP BY user_num ");
        sql.append(") pos ON pos.user_num = u.user_num ");

        /*
         * 현재 소속 클럽
         *
         * clubs_member.status:
         * 1 = ACTIVE
         * 2 = LEFT
         * 3 = KICKED
         *
         * clubs_member.role:
         * 1 = MEMBER
         * 2 = LEADER
         */
        sql.append("LEFT JOIN ( ");
        sql.append("      SELECT user_num, ");
        sql.append("             MIN(clubs_num) AS clubs_num, ");
        sql.append("             MAX(role) AS role, ");
        sql.append("             MIN(created_at) AS created_at ");
        sql.append("      FROM clubs_member ");
        sql.append("      WHERE status = 1 ");
        sql.append("      GROUP BY user_num ");
        sql.append(") cm ON cm.user_num = u.user_num ");

        sql.append("LEFT JOIN clubs c ");
        sql.append("  ON c.club_num = cm.clubs_num ");
        sql.append(" AND c.status = 1 ");

        /*
         * 간단 경기 스탯
         */
        sql.append("LEFT JOIN ( ");
        sql.append("      SELECT user_num, ");
        sql.append("             COUNT(DISTINCT match_num) AS match_count, ");
        sql.append("             NVL(SUM(goal), 0) AS goal_count, ");
        sql.append("             NVL(SUM(assist), 0) AS assist_count ");
        sql.append("      FROM match_player_records ");
        sql.append("      GROUP BY user_num ");
        sql.append(") stat ON stat.user_num = u.user_num ");

        /*
         * MOM 득표/선정 횟수 간단 표시
         * 발표용 선수 카드에서는 target_user_num 기준 카운트로 충분히 보여준다.
         */
        sql.append("LEFT JOIN ( ");
        sql.append("      SELECT target_user_num AS user_num, ");
        sql.append("             COUNT(*) AS mom_count ");
        sql.append("      FROM mom_votes ");
        sql.append("      GROUP BY target_user_num ");
        sql.append(") mom ON mom.user_num = u.user_num ");

        /*
         * 매너 점수
         */
        sql.append("LEFT JOIN ( ");
        sql.append("      SELECT target_user_id AS user_num, ");
        sql.append("             COUNT(*) AS manner_score ");
        sql.append("      FROM manner_votes ");
        sql.append("      GROUP BY target_user_id ");
        sql.append(") manner ON manner.user_num = u.user_num ");

        sql.append("WHERE u.status = 1 ");
        sql.append("AND u.role NOT IN (3, 9) ");
        sql.append("AND u.user_num <> ? ");

        return sql.toString();
    }

    /**
     * 검색/필터 WHERE 추가
     */
    private void appendWhere(StringBuilder sql, PlayerSearchConditionVO condition) {
        if (condition == null) {
            return;
        }

        if (condition.hasKeyword()) {
            sql.append("AND ( ");
            sql.append("       LOWER(u.nickname) LIKE ? ");
            sql.append("    OR LOWER(u.login_id) LIKE ? ");
            sql.append("    OR LOWER(NVL(c.name, '')) LIKE ? ");
            sql.append(") ");
        }

        String position = condition.getPosition();

        if ("GK".equals(position)) {
            sql.append("AND NVL(pos.has_gk, 0) = 1 ");
        } else if ("DF".equals(position)) {
            sql.append("AND NVL(pos.has_df, 0) = 1 ");
        } else if ("MF".equals(position)) {
            sql.append("AND NVL(pos.has_mf, 0) = 1 ");
        } else if ("FW".equals(position)) {
            sql.append("AND NVL(pos.has_fw, 0) = 1 ");
        }

        String tier = condition.getTier();

        if ("UNRANKED".equals(tier)) {
            sql.append("AND NVL(u.tier_score, 0) = 0 ");
        } else if ("BRONZE".equals(tier)) {
            sql.append("AND NVL(u.tier_score, 0) BETWEEN 1 AND 5 ");
        } else if ("SILVER".equals(tier)) {
            sql.append("AND NVL(u.tier_score, 0) BETWEEN 6 AND 15 ");
        } else if ("GOLD".equals(tier)) {
            sql.append("AND NVL(u.tier_score, 0) BETWEEN 16 AND 99 ");
        } else if ("PLATINUM".equals(tier)) {
            sql.append("AND NVL(u.tier_score, 0) BETWEEN 100 AND 299 ");
        } else if ("DIAMOND".equals(tier)) {
            sql.append("AND NVL(u.tier_score, 0) >= 300 ");
        }

        if (condition.isClubOnly()) {
            sql.append("AND c.club_num IS NOT NULL ");
        } else if (condition.isFreeOnly()) {
            sql.append("AND c.club_num IS NULL ");
        }
    }

    /**
     * 기본 파라미터 바인딩
     */
    private int bindBaseParams(
            PreparedStatement pstmt,
            int index,
            PlayerSearchConditionVO condition) throws Exception {

        pstmt.setInt(index++, condition.getLoginUserNum());

        return index;
    }

    /**
     * 검색어 파라미터 바인딩
     */
    private int bindWhereParams(
            PreparedStatement pstmt,
            int index,
            PlayerSearchConditionVO condition) throws Exception {

        if (condition != null && condition.hasKeyword()) {
            String key = "%" + condition.getKeyword().trim().toLowerCase() + "%";

            pstmt.setString(index++, key);
            pstmt.setString(index++, key);
            pstmt.setString(index++, key);
        }

        return index;
    }

    /**
     * 정렬 조건
     */
    private String buildOrderBy(String sort) {
        if ("name".equals(sort)) {
            return ""
                + "ORDER BY u.nickname ASC, "
                + "         u.user_num DESC ";
        }

        if ("tier".equals(sort)) {
            return ""
                + "ORDER BY NVL(u.tier_score, 0) DESC, "
                + "         NVL(stat.match_count, 0) DESC, "
                + "         u.user_num DESC ";
        }

        if ("goal".equals(sort)) {
            return ""
                + "ORDER BY NVL(stat.goal_count, 0) DESC, "
                + "         NVL(stat.assist_count, 0) DESC, "
                + "         u.user_num DESC ";
        }

        return ""
            + "ORDER BY u.created_at DESC, "
            + "         u.user_num DESC ";
    }

    /**
     * ResultSet -> PlayerListVO
     */
    private PlayerListVO mapPlayer(ResultSet rs) throws Exception {
        PlayerListVO player = new PlayerListVO();

        player.setUserNum(rs.getInt("user_num"));
        player.setLoginId(rs.getString("login_id"));
        player.setNickname(rs.getString("nickname"));
        player.setProfileImage(rs.getString("profile_image"));

        player.setRole(rs.getInt("role"));
        player.setStatus(rs.getInt("status"));

        player.setPrimaryPosition(rs.getString("primary_position"));
        player.setSubPositions(rs.getString("sub_positions"));

        player.setTierScore(rs.getInt("tier_score"));
        player.setTierLabel(rs.getString("tier_label"));
        player.setTierClassName(rs.getString("tier_class_name"));

        int clubNum = rs.getInt("club_num");

        if (!rs.wasNull()) {
            player.setClubNum(clubNum);
            player.setClubName(rs.getString("club_name"));
            player.setClubPhoto(rs.getString("club_photo"));
            player.setClubRole(rs.getInt("club_role"));
            player.setClubJoinedAt(rs.getTimestamp("club_joined_at"));
            player.setClubJoinedLabel(rs.getString("club_joined_label"));
        }

        player.setMatchCount(rs.getInt("match_count"));
        player.setGoalCount(rs.getInt("goal_count"));
        player.setAssistCount(rs.getInt("assist_count"));
        player.setMomCount(rs.getInt("mom_count"));
        player.setMannerScore(rs.getInt("manner_score"));

        player.setCreatedAtLabel(rs.getString("created_at_label"));
        player.setLastLoginLabel(rs.getString("last_login_label"));

        return player;
    }
    
    /**
     * ResultSet -> PlayerDetailVO
     */
    private PlayerDetailVO mapPlayerDetail(ResultSet rs, int loginUserNum) throws Exception {
        PlayerDetailVO player = new PlayerDetailVO();

        player.setUserNum(rs.getInt("user_num"));
        player.setLoginId(rs.getString("login_id"));
        player.setNickname(rs.getString("nickname"));
        player.setProfileImage(rs.getString("profile_image"));

        player.setRole(rs.getInt("role"));
        player.setStatus(rs.getInt("status"));

        player.setPrimaryPosition(rs.getString("primary_position"));
        player.setSubPositions(rs.getString("sub_positions"));

        player.setTierScore(rs.getInt("tier_score"));
        player.setTierLabel(rs.getString("tier_label"));
        player.setTierClassName(rs.getString("tier_class_name"));

        int clubNum = rs.getInt("club_num");

        if (!rs.wasNull()) {
            player.setClubNum(clubNum);
            player.setClubName(rs.getString("club_name"));
            player.setClubPhoto(rs.getString("club_photo"));
            player.setClubRole(rs.getInt("club_role"));
            player.setClubJoinedAt(rs.getTimestamp("club_joined_at"));
            player.setClubJoinedLabel(rs.getString("club_joined_label"));
        }

        int matchCount = rs.getInt("match_count");
        int goalCount = rs.getInt("goal_count");
        int assistCount = rs.getInt("assist_count");
        int attackPoint = goalCount + assistCount;

        player.setMatchCount(matchCount);
        player.setGoalCount(goalCount);
        player.setAssistCount(assistCount);
        player.setAttackPoint(attackPoint);

        player.setMomCount(rs.getInt("mom_count"));
        player.setMannerScore(rs.getInt("manner_score"));

        player.setCreatedAtLabel(rs.getString("created_at_label"));
        player.setLastLoginLabel(rs.getString("last_login_label"));

        if (matchCount > 0) {
            player.setAvgGoal(round1(goalCount / (double)matchCount));
            player.setAvgAssist(round1(assistCount / (double)matchCount));
            player.setAvgAttackPoint(round1(attackPoint / (double)matchCount));
        } else {
            player.setAvgGoal(0);
            player.setAvgAssist(0);
            player.setAvgAttackPoint(0);
        }

        player.setMine(player.getUserNum() == loginUserNum);

        boolean canChat =
                !player.isMine()
                && player.getStatus() == 1
                && player.getRole() != 3
                && player.getRole() != 9;

        player.setCanChat(canChat);

        player.setProfileHeadline(makeProfileHeadline(player));
        player.setActivityNote(makeActivityNote(player));

        return player;
    }
    
    /**
     * 소수점 1자리 반올림
     */
    private double round1(double value) {
        return Math.round(value * 10.0) / 10.0;
    }

    /**
     * 상세 화면 대표 문구 생성
     */
    private String makeProfileHeadline(PlayerDetailVO player) {
        StringBuilder sb = new StringBuilder();

        sb.append(player.getDisplayTierLabel());
        sb.append(" · ");
        sb.append(player.getPositionText());

        if (player.isHasClub()) {
            sb.append(" · ");
            sb.append(player.getClubName());
        } else {
            sb.append(" · 무소속");
        }

        return sb.toString();
    }

    /**
     * 선수 활동 요약 문구 생성
     */
    private String makeActivityNote(PlayerDetailVO player) {
        if (player.getMatchCount() <= 0) {
            return "아직 공식 경기 기록이 없는 선수입니다.";
        }

        StringBuilder sb = new StringBuilder();

        sb.append("총 ");
        sb.append(player.getMatchCount());
        sb.append("경기에서 ");

        sb.append(player.getGoalCount());
        sb.append("골, ");

        sb.append(player.getAssistCount());
        sb.append("어시스트를 기록했습니다.");

        return sb.toString();
    }

    /**
     * SELECT절 티어 라벨 CASE
     */
    private String getTierLabelSql() {
        return ""
            + "CASE "
            + "    WHEN NVL(u.tier_score, 0) >= 300 THEN '다이아' "
            + "    WHEN NVL(u.tier_score, 0) >= 100 THEN '플래티넘' "
            + "    WHEN NVL(u.tier_score, 0) >= 16 THEN '골드' "
            + "    WHEN NVL(u.tier_score, 0) >= 6 THEN '실버' "
            + "    WHEN NVL(u.tier_score, 0) >= 1 THEN '브론즈' "
            + "    ELSE '미배치' "
            + "END";
    }

    /**
     * SELECT절 티어 CSS 클래스 CASE
     */
    private String getTierClassSql() {
        return ""
            + "CASE "
            + "    WHEN NVL(u.tier_score, 0) >= 300 THEN 'tier-diamond' "
            + "    WHEN NVL(u.tier_score, 0) >= 100 THEN 'tier-platinum' "
            + "    WHEN NVL(u.tier_score, 0) >= 16 THEN 'tier-gold' "
            + "    WHEN NVL(u.tier_score, 0) >= 6 THEN 'tier-silver' "
            + "    WHEN NVL(u.tier_score, 0) >= 1 THEN 'tier-bronze' "
            + "    ELSE 'tier-unranked' "
            + "END";
    }
}