package kr.team.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import kr.team.vo.ClubMemberManageVO;
import kr.util.DBUtil;

/**
 * 클럽 선수 관리 DAO.
 *
 * clubs_member.status
 * 1 = ACTIVE
 * 2 = LEFT
 * 3 = KICKED
 *
 * clubs_member.role
 * 1 = MEMBER
 * 2 = LEADER
 *
 * users.status
 * 1 = ACTIVE
 * 2 = SUSPENDED
 * 3 = DELETED
 */
public class ClubMemberManageDAO {

    private static ClubMemberManageDAO instance = new ClubMemberManageDAO();

    public static ClubMemberManageDAO getInstance() {
        return instance;
    }

    private ClubMemberManageDAO() {}

    /**
     * 로그인 사용자가 팀장으로 관리 중인 클럽 번호 조회.
     *
     * 팀장 판단 기준:
     * 1. clubs.user_num = 로그인 사용자
     * 2. 또는 clubs_member.role = 2 이고 status = 1
     *
     * 반환:
     * - 팀장인 클럽이 있으면 club_num
     * - 없으면 0
     */
    public int getLeaderClubNum(int leaderUserNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT club_num " +
                "  FROM ( " +
                "        SELECT c.club_num " +
                "          FROM clubs c " +
                "         WHERE c.status <> 3 " +
                "           AND ( " +
                "                 c.user_num = ? " +
                "                 OR EXISTS ( " +
                "                      SELECT 1 " +
                "                        FROM clubs_member lm " +
                "                       WHERE lm.clubs_num = c.club_num " +
                "                         AND lm.user_num = ? " +
                "                         AND lm.status = 1 " +
                "                         AND lm.role = 2 " +
                "                 ) " +
                "               ) " +
                "         ORDER BY c.created_at DESC, c.club_num DESC " +
                "       ) " +
                " WHERE ROWNUM = 1";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, leaderUserNum);
            pstmt.setInt(2, leaderUserNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt("club_num");
            }

            return 0;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 특정 클럽의 이름 조회.
     * Action/JSP 상단 타이틀에서 사용할 수 있다.
     */
    public String getClubName(int leaderUserNum, int clubNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT c.name " +
                "  FROM clubs c " +
                " WHERE c.club_num = ? " +
                "   AND c.status <> 3 " +
                "   AND ( " +
                "         c.user_num = ? " +
                "         OR EXISTS ( " +
                "              SELECT 1 " +
                "                FROM clubs_member lm " +
                "               WHERE lm.clubs_num = c.club_num " +
                "                 AND lm.user_num = ? " +
                "                 AND lm.status = 1 " +
                "                 AND lm.role = 2 " +
                "         ) " +
                "       )";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, leaderUserNum);
            pstmt.setInt(3, leaderUserNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getString("name");
            }

            return "";

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 클럽 선수 수 조회.
     *
     * status:
     * 0 = 전체
     * 1 = 활동중
     * 2 = 탈퇴
     * 3 = 강퇴
     *
     * keyword:
     * 닉네임 / 아이디 / 이름 검색
     */
    public int getClubMemberCount(
            int leaderUserNum,
            int clubNum,
            int status,
            String keyword) throws Exception {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();

            sql.append("SELECT COUNT(*) ");
            sql.append("  FROM clubs_member cm ");
            sql.append("  JOIN users u ON u.user_num = cm.user_num ");
            sql.append(" WHERE cm.clubs_num = ? ");
            sql.append("   AND EXISTS ( ");
            sql.append("        SELECT 1 ");
            sql.append("          FROM clubs c ");
            sql.append("         WHERE c.club_num = cm.clubs_num ");
            sql.append("           AND c.status <> 3 ");
            sql.append("           AND ( ");
            sql.append("                 c.user_num = ? ");
            sql.append("                 OR EXISTS ( ");
            sql.append("                      SELECT 1 ");
            sql.append("                        FROM clubs_member lm ");
            sql.append("                       WHERE lm.clubs_num = c.club_num ");
            sql.append("                         AND lm.user_num = ? ");
            sql.append("                         AND lm.status = 1 ");
            sql.append("                         AND lm.role = 2 ");
            sql.append("                 ) ");
            sql.append("               ) ");
            sql.append("   ) ");

            if (isValidMemberStatus(status)) {
                sql.append("   AND cm.status = ? ");
            }

            if (isNotBlank(keyword)) {
                sql.append("   AND ( ");
                sql.append("         UPPER(u.nickname) LIKE ? ");
                sql.append("         OR UPPER(u.login_id) LIKE ? ");
                sql.append("         OR UPPER(u.name) LIKE ? ");
                sql.append("       ) ");
            }

            pstmt = conn.prepareStatement(sql.toString());

            int idx = 1;
            pstmt.setInt(idx++, clubNum);
            pstmt.setInt(idx++, leaderUserNum);
            pstmt.setInt(idx++, leaderUserNum);

            if (isValidMemberStatus(status)) {
                pstmt.setInt(idx++, status);
            }

            if (isNotBlank(keyword)) {
                String likeKeyword = "%" + keyword.trim().toUpperCase() + "%";
                pstmt.setString(idx++, likeKeyword);
                pstmt.setString(idx++, likeKeyword);
                pstmt.setString(idx++, likeKeyword);
            }

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt(1);
            }

            return 0;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 클럽 선수 목록 조회.
     *
     * Oracle 11g 호환을 위해 ROWNUM 방식으로 페이징한다.
     */
    public List<ClubMemberManageVO> getClubMemberList(
            int leaderUserNum,
            int clubNum,
            int status,
            String keyword,
            int startRow,
            int endRow) throws Exception {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        List<ClubMemberManageVO> list = new ArrayList<ClubMemberManageVO>();

        try {
            conn = DBUtil.getConnection();

            StringBuilder inner = new StringBuilder();

            inner.append("SELECT cm.clubs_num, ");
            inner.append("       cm.user_num, ");
            inner.append("       cm.created_at AS joined_at, ");
            inner.append("       cm.status AS member_status, ");
            inner.append("       cm.role AS member_role, ");
            inner.append("       u.login_id, ");
            inner.append("       u.name AS user_name, ");
            inner.append("       u.nickname, ");
            inner.append("       u.profile_image, ");
            inner.append("       u.status AS user_status, ");
            inner.append("       NVL(u.tier_score, 0) AS tier_score, ");
            inner.append("       TO_CHAR(up.position) AS primary_position, ");

            /*
             * 완료 경기 참여 수.
             * match_attendance.status = 2 를 참석으로 사용한다.
             * matches.status = 3 을 완료 경기로 사용한다.
             */
            inner.append("       NVL(( ");
            inner.append("            SELECT COUNT(*) ");
            inner.append("              FROM match_attendance ma ");
            inner.append("              JOIN matches m ON m.match_num = ma.match_num ");
            inner.append("             WHERE ma.user_num = cm.user_num ");
            inner.append("               AND ma.club_num = cm.clubs_num ");
            inner.append("               AND ma.status = 2 ");
            inner.append("               AND m.status = 3 ");
            inner.append("       ), 0) AS match_count, ");

            /*
             * 골 수.
             */
            inner.append("       NVL(( ");
            inner.append("            SELECT SUM(NVL(mpr.goal, 0)) ");
            inner.append("              FROM match_player_records mpr ");
            inner.append("              JOIN match_attendance ma ");
            inner.append("                ON ma.match_num = mpr.match_num ");
            inner.append("               AND ma.user_num = mpr.user_num ");
            inner.append("             WHERE mpr.user_num = cm.user_num ");
            inner.append("               AND ma.club_num = cm.clubs_num ");
            inner.append("               AND ma.status = 2 ");
            inner.append("       ), 0) AS goal_count, ");

            /*
             * 어시스트 수.
             */
            inner.append("       NVL(( ");
            inner.append("            SELECT SUM(NVL(mpr.assist, 0)) ");
            inner.append("              FROM match_player_records mpr ");
            inner.append("              JOIN match_attendance ma ");
            inner.append("                ON ma.match_num = mpr.match_num ");
            inner.append("               AND ma.user_num = mpr.user_num ");
            inner.append("             WHERE mpr.user_num = cm.user_num ");
            inner.append("               AND ma.club_num = cm.clubs_num ");
            inner.append("               AND ma.status = 2 ");
            inner.append("       ), 0) AS assist_count, ");

            /*
             * MOM 횟수.
             * 경기별 최다 득표자 1명을 MOM으로 보고 집계한다.
             */
            inner.append("       NVL(( ");
            inner.append("            SELECT COUNT(*) ");
            inner.append("              FROM ( ");
            inner.append("                    SELECT match_num, target_user_num ");
            inner.append("                      FROM ( ");
            inner.append("                            SELECT v.match_num, ");
            inner.append("                                   v.target_user_num, ");
            inner.append("                                   v.vote_count, ");
            inner.append("                                   ROW_NUMBER() OVER ( ");
            inner.append("                                       PARTITION BY v.match_num ");
            inner.append("                                       ORDER BY v.vote_count DESC, v.target_user_num ASC ");
            inner.append("                                   ) AS rn ");
            inner.append("                              FROM ( ");
            inner.append("                                    SELECT mv.match_num, ");
            inner.append("                                           mv.target_user_num, ");
            inner.append("                                           COUNT(*) AS vote_count ");
            inner.append("                                      FROM mom_votes mv ");
            inner.append("                                      JOIN matches m ON m.match_num = mv.match_num ");
            inner.append("                                     WHERE m.status = 3 ");
            inner.append("                                     GROUP BY mv.match_num, mv.target_user_num ");
            inner.append("                                   ) v ");
            inner.append("                           ) ");
            inner.append("                     WHERE rn = 1 ");
            inner.append("                   ) mom ");
            inner.append("             WHERE mom.target_user_num = cm.user_num ");
            inner.append("       ), 0) AS mom_count ");

            inner.append("  FROM clubs_member cm ");
            inner.append("  JOIN users u ON u.user_num = cm.user_num ");

            /*
             * 주 포지션.
             * 혹시 주 포지션이 중복 저장되어도 한 줄만 나오도록 MIN 사용.
             */
            inner.append("  LEFT JOIN ( ");
            inner.append("        SELECT user_num, MIN(position) AS position ");
            inner.append("          FROM User_Position ");
            inner.append("         WHERE is_primary = 1 ");
            inner.append("         GROUP BY user_num ");
            inner.append("  ) up ON up.user_num = u.user_num ");

            inner.append(" WHERE cm.clubs_num = ? ");

            /*
             * 이 클럽을 현재 로그인 사용자가 관리할 수 있는지 검증.
             */
            inner.append("   AND EXISTS ( ");
            inner.append("        SELECT 1 ");
            inner.append("          FROM clubs c ");
            inner.append("         WHERE c.club_num = cm.clubs_num ");
            inner.append("           AND c.status <> 3 ");
            inner.append("           AND ( ");
            inner.append("                 c.user_num = ? ");
            inner.append("                 OR EXISTS ( ");
            inner.append("                      SELECT 1 ");
            inner.append("                        FROM clubs_member lm ");
            inner.append("                       WHERE lm.clubs_num = c.club_num ");
            inner.append("                         AND lm.user_num = ? ");
            inner.append("                         AND lm.status = 1 ");
            inner.append("                         AND lm.role = 2 ");
            inner.append("                 ) ");
            inner.append("               ) ");
            inner.append("   ) ");

            if (isValidMemberStatus(status)) {
                inner.append("   AND cm.status = ? ");
            }

            if (isNotBlank(keyword)) {
                inner.append("   AND ( ");
                inner.append("         UPPER(u.nickname) LIKE ? ");
                inner.append("         OR UPPER(u.login_id) LIKE ? ");
                inner.append("         OR UPPER(u.name) LIKE ? ");
                inner.append("       ) ");
            }

            /*
             * 정렬:
             * 1. 팀장 먼저
             * 2. 활동중 → 탈퇴 → 강퇴
             * 3. 입단일 빠른 순
             */
            inner.append(" ORDER BY ");
            inner.append("       CASE WHEN cm.role = 2 THEN 0 ELSE 1 END, ");
            inner.append("       cm.status ASC, ");
            inner.append("       cm.created_at ASC, ");
            inner.append("       u.nickname ASC ");

            String sql =
                "SELECT * " +
                "  FROM ( " +
                "        SELECT a.*, ROWNUM rnum " +
                "          FROM ( " + inner.toString() + " ) a " +
                "         WHERE ROWNUM <= ? " +
                "       ) " +
                " WHERE rnum >= ?";

            pstmt = conn.prepareStatement(sql);

            int idx = 1;
            pstmt.setInt(idx++, clubNum);
            pstmt.setInt(idx++, leaderUserNum);
            pstmt.setInt(idx++, leaderUserNum);

            if (isValidMemberStatus(status)) {
                pstmt.setInt(idx++, status);
            }

            if (isNotBlank(keyword)) {
                String likeKeyword = "%" + keyword.trim().toUpperCase() + "%";
                pstmt.setString(idx++, likeKeyword);
                pstmt.setString(idx++, likeKeyword);
                pstmt.setString(idx++, likeKeyword);
            }

            pstmt.setInt(idx++, endRow);
            pstmt.setInt(idx++, startRow);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                ClubMemberManageVO vo = new ClubMemberManageVO();

                vo.setClubNum(rs.getInt("clubs_num"));
                vo.setUserNum(rs.getInt("user_num"));
                vo.setJoinedAt(rs.getTimestamp("joined_at"));
                vo.setMemberStatus(rs.getInt("member_status"));
                vo.setMemberRole(rs.getInt("member_role"));

                vo.setLoginId(rs.getString("login_id"));
                vo.setUserName(rs.getString("user_name"));
                vo.setNickname(rs.getString("nickname"));
                vo.setProfileImage(rs.getString("profile_image"));
                vo.setUserStatus(rs.getInt("user_status"));
                vo.setTierScore(rs.getInt("tier_score"));
                vo.setPrimaryPosition(rs.getString("primary_position"));

                vo.setMatchCount(rs.getInt("match_count"));
                vo.setGoalCount(rs.getInt("goal_count"));
                vo.setAssistCount(rs.getInt("assist_count"));
                vo.setMomCount(rs.getInt("mom_count"));

                vo.setMe(rs.getInt("user_num") == leaderUserNum);

                list.add(vo);
            }

            return list;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 상태별 선수 수 조회.
     *
     * 반환 Map key:
     * 0 = 전체
     * 1 = 활동중
     * 2 = 탈퇴
     * 3 = 강퇴
     */
    public Map<Integer, Integer> getClubMemberStatusCounts(
            int leaderUserNum,
            int clubNum,
            String keyword) throws Exception {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        Map<Integer, Integer> counts = new HashMap<Integer, Integer>();

        counts.put(Integer.valueOf(0), Integer.valueOf(0));
        counts.put(Integer.valueOf(1), Integer.valueOf(0));
        counts.put(Integer.valueOf(2), Integer.valueOf(0));
        counts.put(Integer.valueOf(3), Integer.valueOf(0));

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();

            sql.append("SELECT cm.status, COUNT(*) cnt ");
            sql.append("  FROM clubs_member cm ");
            sql.append("  JOIN users u ON u.user_num = cm.user_num ");
            sql.append(" WHERE cm.clubs_num = ? ");
            sql.append("   AND EXISTS ( ");
            sql.append("        SELECT 1 ");
            sql.append("          FROM clubs c ");
            sql.append("         WHERE c.club_num = cm.clubs_num ");
            sql.append("           AND c.status <> 3 ");
            sql.append("           AND ( ");
            sql.append("                 c.user_num = ? ");
            sql.append("                 OR EXISTS ( ");
            sql.append("                      SELECT 1 ");
            sql.append("                        FROM clubs_member lm ");
            sql.append("                       WHERE lm.clubs_num = c.club_num ");
            sql.append("                         AND lm.user_num = ? ");
            sql.append("                         AND lm.status = 1 ");
            sql.append("                         AND lm.role = 2 ");
            sql.append("                 ) ");
            sql.append("               ) ");
            sql.append("   ) ");

            if (isNotBlank(keyword)) {
                sql.append("   AND ( ");
                sql.append("         UPPER(u.nickname) LIKE ? ");
                sql.append("         OR UPPER(u.login_id) LIKE ? ");
                sql.append("         OR UPPER(u.name) LIKE ? ");
                sql.append("       ) ");
            }

            sql.append(" GROUP BY cm.status ");

            pstmt = conn.prepareStatement(sql.toString());

            int idx = 1;
            pstmt.setInt(idx++, clubNum);
            pstmt.setInt(idx++, leaderUserNum);
            pstmt.setInt(idx++, leaderUserNum);

            if (isNotBlank(keyword)) {
                String likeKeyword = "%" + keyword.trim().toUpperCase() + "%";
                pstmt.setString(idx++, likeKeyword);
                pstmt.setString(idx++, likeKeyword);
                pstmt.setString(idx++, likeKeyword);
            }

            rs = pstmt.executeQuery();

            int total = 0;

            while (rs.next()) {
                int memberStatus = rs.getInt("status");
                int count = rs.getInt("cnt");

                counts.put(Integer.valueOf(memberStatus), Integer.valueOf(count));
                total += count;
            }

            counts.put(Integer.valueOf(0), Integer.valueOf(total));

            return counts;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 선수 강퇴 처리.
     *
     * 조건:
     * 1. 로그인 사용자가 해당 클럽 팀장
     * 2. 대상은 해당 클럽의 활동중인 일반 팀원
     * 3. 대상은 팀장 본인이 아님
     *
     * 처리:
     * 1. clubs_member.status = 3(KICKED)
     * 2. 진행중/예정 매치 참석 상태 자동 취소
     * 3. 대상자에게 알림 발송
     *
     * 현재 clubs_member 테이블에 kick_reason 컬럼이 없기 때문에,
     * kickReason은 길이 검증만 수행한다.
     * 사유 저장이 필요하면 다음 단계에서 kick_reason 컬럼을 추가하면 된다.
     */
    public void kickMember(
            int leaderUserNum,
            int clubNum,
            int targetUserNum,
            String kickReason) throws Exception {

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            if (!isLeaderOfClub(conn, leaderUserNum, clubNum)) {
                throw new IllegalStateException("NOT_LEADER");
            }

            if (leaderUserNum == targetUserNum) {
                throw new IllegalStateException("CANNOT_KICK_SELF");
            }

            kickReason = normalizeKickReason(kickReason);

            MemberProcessInfo memberInfo =
                    getMemberForKickUpdate(conn, clubNum, targetUserNum);

            if (memberInfo == null) {
                throw new IllegalStateException("MEMBER_NOT_FOUND");
            }

            if (memberInfo.status != 1) {
                throw new IllegalStateException("MEMBER_NOT_ACTIVE");
            }

            if (memberInfo.role == 2) {
                throw new IllegalStateException("CANNOT_KICK_LEADER");
            }

            /*
             * 1. 강퇴 처리.
             * status = 3 은 KICKED/블랙리스트 역할.
             */
            String updateSql =
                "UPDATE clubs_member " +
                "   SET status = 3 " +
                " WHERE clubs_num = ? " +
                "   AND user_num = ? " +
                "   AND status = 1 " +
                "   AND role = 1";

            pstmt = conn.prepareStatement(updateSql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, targetUserNum);

            int updated = pstmt.executeUpdate();

            if (updated == 0) {
                throw new IllegalStateException("KICK_FAILED");
            }

            close(pstmt);
            pstmt = null;

            /*
             * 2. 진행중/예정 매치 참석 자동 취소.
             *
             * match_attendance.status
             * 1 = 미응답
             * 2 = 참석
             * 3 = 취소
             *
             * matches.status
             * 1 = 모집중
             * 2 = 확정/모집마감
             * 3 = 경기완료
             * 4 = 취소
             */
            String cancelAttendanceSql =
                "UPDATE match_attendance ma " +
                "   SET ma.status = 3 " +
                " WHERE ma.club_num = ? " +
                "   AND ma.user_num = ? " +
                "   AND ma.status = 2 " +
                "   AND EXISTS ( " +
                "        SELECT 1 " +
                "          FROM matches m " +
                "         WHERE m.match_num = ma.match_num " +
                "           AND m.status IN (1, 2) " +
                "   )";

            pstmt = conn.prepareStatement(cancelAttendanceSql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, targetUserNum);
            pstmt.executeUpdate();

            close(pstmt);
            pstmt = null;

            /*
             * 3. 강퇴된 회원에게 알림.
             * 요구사항상 사유는 비공개이므로 content에 사유를 넣지 않는다.
             */
            insertNotification(
                conn,
                targetUserNum,
                "클럽 방출 안내",
                memberInfo.clubName + "에서 방출되었습니다. 해당 클럽에는 재가입할 수 없습니다.",
                1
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

            DBUtil.executeClose(null, pstmt, conn);
        }
    }

    /**
     * 클럽장 권한 확인.
     */
    private boolean isLeaderOfClub(Connection conn, int leaderUserNum, int clubNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT COUNT(*) " +
                "  FROM clubs c " +
                " WHERE c.club_num = ? " +
                "   AND c.status <> 3 " +
                "   AND ( " +
                "         c.user_num = ? " +
                "         OR EXISTS ( " +
                "              SELECT 1 " +
                "                FROM clubs_member lm " +
                "               WHERE lm.clubs_num = c.club_num " +
                "                 AND lm.user_num = ? " +
                "                 AND lm.status = 1 " +
                "                 AND lm.role = 2 " +
                "         ) " +
                "       )";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, leaderUserNum);
            pstmt.setInt(3, leaderUserNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt(1) > 0;
            }

            return false;

        } finally {
            close(rs);
            close(pstmt);
        }
    }

    /**
     * 강퇴 대상 멤버 조회 + 잠금.
     * 동시에 같은 멤버를 처리하지 못하도록 FOR UPDATE를 사용한다.
     */
    private MemberProcessInfo getMemberForKickUpdate(
            Connection conn,
            int clubNum,
            int targetUserNum) throws Exception {

        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT cm.clubs_num, " +
                "       cm.user_num, " +
                "       cm.status, " +
                "       cm.role, " +
                "       c.name AS club_name, " +
                "       u.nickname " +
                "  FROM clubs_member cm " +
                "  JOIN clubs c ON c.club_num = cm.clubs_num " +
                "  JOIN users u ON u.user_num = cm.user_num " +
                " WHERE cm.clubs_num = ? " +
                "   AND cm.user_num = ? " +
                " FOR UPDATE OF cm.status";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, targetUserNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                MemberProcessInfo info = new MemberProcessInfo();

                info.clubNum = rs.getInt("clubs_num");
                info.userNum = rs.getInt("user_num");
                info.status = rs.getInt("status");
                info.role = rs.getInt("role");
                info.clubName = rs.getString("club_name");
                info.nickname = rs.getString("nickname");

                return info;
            }

            return null;

        } finally {
            close(rs);
            close(pstmt);
        }
    }

    /**
     * 알림 INSERT.
     */
    private void insertNotification(
            Connection conn,
            int userNum,
            String title,
            String content,
            int type) throws Exception {

        PreparedStatement pstmt = null;

        try {
            String sql =
                "INSERT INTO notification ( " +
                "    notification_num, user_num, title, content, notification_type, is_read, created_at " +
                ") VALUES ( " +
                "    notification_seq.NEXTVAL, ?, ?, ?, ?, 0, SYSDATE " +
                ")";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            pstmt.setString(2, title);
            pstmt.setString(3, content);
            pstmt.setInt(4, type);

            pstmt.executeUpdate();

        } finally {
            close(pstmt);
        }
    }

    private String normalizeKickReason(String kickReason) {
        if (kickReason == null) {
            return "";
        }

        kickReason = kickReason.trim();

        if (kickReason.length() > 200) {
            throw new IllegalArgumentException("KICK_REASON_TOO_LONG");
        }

        return kickReason;
    }

    private boolean isValidMemberStatus(int status) {
        return status >= 1 && status <= 3;
    }

    private boolean isNotBlank(String value) {
        return value != null && value.trim().length() > 0;
    }

    private void close(AutoCloseable ac) {
        if (ac != null) {
            try {
                ac.close();
            } catch (Exception ignored) {}
        }
    }

    private static class MemberProcessInfo {
        int clubNum;
        int userNum;
        int status;
        int role;
        String clubName;
        String nickname;
    }
}