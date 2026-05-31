package kr.team.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import kr.team.vo.ClubJoinRequestVO;
import kr.util.DBUtil;

public class ClubJoinRequestDAO {

    private static ClubJoinRequestDAO instance = new ClubJoinRequestDAO();

    public static ClubJoinRequestDAO getInstance() {
        return instance;
    }

    private ClubJoinRequestDAO() {}

    /*
     * club_join_requests.status
     * 1 = PENDING
     * 2 = APPROVED
     * 3 = REJECTED
     * 4 = CANCELED
     *
     * clubs.status
     * 1 = 모집중
     * 2 = 모집마감
     * 3 = 해체
     *
     * clubs_member.status
     * 1 = 정상
     * 2 = 탈퇴
     * 3 = 강퇴
     *
     * clubs_member.role
     * 1 = 일반 팀원
     * 2 = 팀장
     */

    public int getJoinRequestStatus(int userNum, int clubNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT status " +
                "  FROM ( " +
                "        SELECT status " +
                "          FROM club_join_requests " +
                "         WHERE user_num = ? " +
                "           AND club_num = ? " +
                "         ORDER BY requested_at DESC, request_id DESC " +
                "       ) " +
                " WHERE ROWNUM = 1";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            pstmt.setInt(2, clubNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt("status");
            }

            return 0;
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 로그인 사용자가 현재 가입 신청 대기중인 클럽 번호 목록 조회.
     *
     * club_join_requests.status
     * 1 = PENDING
     */
    public Set<Integer> getMyPendingClubNumSet(int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        Set<Integer> pendingClubNumSet = new HashSet<Integer>();

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT club_num " +
                "  FROM club_join_requests " +
                " WHERE user_num = ? " +
                "   AND status = 1";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                pendingClubNumSet.add(Integer.valueOf(rs.getInt("club_num")));
            }

            return pendingClubNumSet;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 가입 신청 처리.
     *
     * 검증:
     * 1. 로그인 사용자 무소속 여부
     * 2. 클럽 모집중 여부
     * 3. 해당 팀 PENDING 중복 신청 여부
     * 4. 해당 팀 강퇴 이력 여부
     *
     * 처리:
     * 1. club_join_requests INSERT status=1
     * 2. 팀장에게 notification INSERT
     */
    public void insertJoinRequest(int userNum, int clubNum, String requestMessage) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            // 1. 사용자가 이미 정상 소속팀이 있는지 확인
            if (getMyActiveClubNum(conn, userNum) > 0) {
                throw new IllegalStateException("ALREADY_HAS_CLUB");
            }

            // 2. 클럽 상태와 팀장 조회
            ClubInfo clubInfo = getClubInfo(conn, clubNum);

            if (clubInfo == null) {
                throw new IllegalStateException("CLUB_NOT_FOUND");
            }

            if (clubInfo.status == 3) {
                throw new IllegalStateException("CLUB_DISBANDED");
            }

            if (clubInfo.status != 1) {
                throw new IllegalStateException("CLUB_NOT_RECRUITING");
            }

            // 정원이 이미 찬 클럽은 가입 신청 불가
            if (isClubFull(conn, clubNum)) {
                throw new IllegalStateException("CLUB_FULL");
            }

            // 3. 같은 팀에 PENDING 신청 중복 방지
            if (hasPendingRequest(conn, userNum, clubNum)) {
                throw new IllegalStateException("ALREADY_PENDING");
            }

            // 4. 해당 팀 강퇴 이력 차단
            if (hasKickedHistory(conn, userNum, clubNum)) {
                throw new IllegalStateException("KICKED_HISTORY");
            }

            // 5. 신청 메시지 길이 보정
            if (requestMessage == null) {
                requestMessage = "";
            }

            requestMessage = requestMessage.trim();

            if (requestMessage.length() > 200) {
                throw new IllegalArgumentException("REQUEST_MESSAGE_TOO_LONG");
            }

            // 6. 가입 신청 INSERT
            String insertSql =
                "INSERT INTO club_join_requests ( " +
                "    request_id, user_num, club_num, status, requested_at, request_message " +
                ") VALUES ( " +
                "    club_join_requests_seq.NEXTVAL, ?, ?, 1, SYSDATE, ? " +
                ")";

            pstmt = conn.prepareStatement(insertSql);
            pstmt.setInt(1, userNum);
            pstmt.setInt(2, clubNum);
            pstmt.setString(3, requestMessage);

            pstmt.executeUpdate();

            close(pstmt);
            pstmt = null;

            // 7. 팀장 알림 INSERT
            insertNotification(conn, clubInfo.leaderUserNum,
            	    "팀 가입 신청",
            	    clubInfo.clubName + "에 새로운 가입 신청이 도착했습니다.",
            	    1,
            	    "/user/team/applications/manage.do"   // ← 수정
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
    }

    /**
     * 신청자 기준 가입 신청 건수 조회.
     *
     * status
     * 0 = 전체
     * 1 = PENDING
     * 2 = APPROVED
     * 3 = REJECTED
     * 4 = CANCELED
     *
     * keyword가 있으면 클럽명 부분 검색을 적용한다.
     */
    public int getMyJoinRequestCount(int userNum, int status, String keyword) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();
            sql.append("SELECT COUNT(*) ");
            sql.append("  FROM club_join_requests r ");
            sql.append("  JOIN clubs c ON c.club_num = r.club_num ");
            sql.append(" WHERE r.user_num = ? ");

            if (isValidRequestStatus(status)) {
                sql.append("   AND r.status = ? ");
            }

            if (isNotBlank(keyword)) {
                sql.append("   AND UPPER(c.name) LIKE ? ");
            }

            pstmt = conn.prepareStatement(sql.toString());

            int idx = 1;
            pstmt.setInt(idx++, userNum);

            if (isValidRequestStatus(status)) {
                pstmt.setInt(idx++, status);
            }

            if (isNotBlank(keyword)) {
                pstmt.setString(idx++, "%" + keyword.trim().toUpperCase() + "%");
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
     * 신청자 기준 가입 신청 목록 조회.
     *
     * Oracle 11g 호환을 위해 ROWNUM 방식으로 페이징 처리한다.
     */
    public List<ClubJoinRequestVO> getMyJoinRequestList(
            int userNum,
            int status,
            String keyword,
            int startRow,
            int endRow) throws Exception {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        List<ClubJoinRequestVO> list = new ArrayList<ClubJoinRequestVO>();

        try {
            conn = DBUtil.getConnection();

            StringBuilder inner = new StringBuilder();

            inner.append("SELECT r.request_id, ");
            inner.append("       r.user_num, ");
            inner.append("       r.club_num, ");
            inner.append("       r.status, ");
            inner.append("       r.requested_at, ");
            inner.append("       r.processed_at, ");
            inner.append("       r.reject_reason, ");
            inner.append("       r.request_message, ");
            inner.append("       c.name AS club_name, ");
            inner.append("       c.photo AS club_photo, ");
            inner.append("       c.region AS club_region, ");
            inner.append("       c.status AS club_status, ");
            inner.append("       c.tier_score AS club_tier_score, ");
            inner.append("       u.nickname AS leader_nickname, ");
            inner.append("       NVL((SELECT COUNT(*) ");
            inner.append("              FROM clubs_member cm ");
            inner.append("             WHERE cm.clubs_num = c.club_num ");
            inner.append("               AND cm.status = 1), 0) AS member_count ");
            inner.append("  FROM club_join_requests r ");
            inner.append("  JOIN clubs c ON c.club_num = r.club_num ");
            inner.append("  LEFT JOIN users u ON u.user_num = c.user_num ");
            inner.append(" WHERE r.user_num = ? ");

            if (isValidRequestStatus(status)) {
                inner.append("   AND r.status = ? ");
            }

            if (isNotBlank(keyword)) {
                inner.append("   AND UPPER(c.name) LIKE ? ");
            }

            inner.append(" ORDER BY r.requested_at DESC, r.request_id DESC ");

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
            pstmt.setInt(idx++, userNum);

            if (isValidRequestStatus(status)) {
                pstmt.setInt(idx++, status);
            }

            if (isNotBlank(keyword)) {
                pstmt.setString(idx++, "%" + keyword.trim().toUpperCase() + "%");
            }

            pstmt.setInt(idx++, endRow);
            pstmt.setInt(idx++, startRow);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                ClubJoinRequestVO vo = new ClubJoinRequestVO();

                vo.setRequestId(rs.getInt("request_id"));
                vo.setUserNum(rs.getInt("user_num"));
                vo.setClubNum(rs.getInt("club_num"));
                vo.setStatus(rs.getInt("status"));
                vo.setRequestedAt(rs.getTimestamp("requested_at"));
                vo.setProcessedAt(rs.getTimestamp("processed_at"));
                vo.setRejectReason(rs.getString("reject_reason"));
                vo.setRequestMessage(rs.getString("request_message"));

                vo.setClubName(rs.getString("club_name"));
                vo.setClubPhoto(rs.getString("club_photo"));
                vo.setClubRegion(rs.getString("club_region"));
                vo.setClubStatus(rs.getInt("club_status"));
                vo.setClubTierScore(rs.getInt("club_tier_score"));
                vo.setLeaderNickname(rs.getString("leader_nickname"));
                vo.setMemberCount(rs.getInt("member_count"));

                list.add(vo);
            }

            return list;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }
    
    /**
     * 신청자 기준 상태별 가입 신청 건수 조회.
     *
     * 반환 Map key
     * 0 = 전체
     * 1 = PENDING
     * 2 = APPROVED
     * 3 = REJECTED
     * 4 = CANCELED
     */
    public Map<Integer, Integer> getMyJoinRequestStatusCounts(int userNum, String keyword) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        Map<Integer, Integer> counts = new HashMap<Integer, Integer>();

        counts.put(Integer.valueOf(0), Integer.valueOf(0));
        counts.put(Integer.valueOf(1), Integer.valueOf(0));
        counts.put(Integer.valueOf(2), Integer.valueOf(0));
        counts.put(Integer.valueOf(3), Integer.valueOf(0));
        counts.put(Integer.valueOf(4), Integer.valueOf(0));

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();

            sql.append("SELECT r.status, COUNT(*) cnt ");
            sql.append("  FROM club_join_requests r ");
            sql.append("  JOIN clubs c ON c.club_num = r.club_num ");
            sql.append(" WHERE r.user_num = ? ");

            if (isNotBlank(keyword)) {
                sql.append("   AND UPPER(c.name) LIKE ? ");
            }

            sql.append(" GROUP BY r.status ");

            pstmt = conn.prepareStatement(sql.toString());

            int idx = 1;
            pstmt.setInt(idx++, userNum);

            if (isNotBlank(keyword)) {
                pstmt.setString(idx++, "%" + keyword.trim().toUpperCase() + "%");
            }

            rs = pstmt.executeQuery();

            int total = 0;

            while (rs.next()) {
                int requestStatus = rs.getInt("status");
                int count = rs.getInt("cnt");

                counts.put(Integer.valueOf(requestStatus), Integer.valueOf(count));
                total += count;
            }

            counts.put(Integer.valueOf(0), Integer.valueOf(total));

            return counts;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }
    
    public Map<Integer, Integer> getMyJoinRequestStatusCounts(int userNum) throws Exception {
        return getMyJoinRequestStatusCounts(userNum, null);
    }
    
    /**
     * 신청자 본인의 PENDING 가입 신청만 취소한다.
     *
     * 조건:
     * 1. request_id가 본인 신청 건이어야 함
     * 2. status = 1(PENDING) 상태여야 함
     *
     * 처리:
     * status = 4(CANCELED)
     */
    public void cancelPendingRequest(int userNum, int requestId) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "UPDATE club_join_requests " +
                "   SET status = 4, " +
                "       processed_at = SYSDATE " +
                " WHERE request_id = ? " +
                "   AND user_num = ? " +
                "   AND status = 1";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, requestId);
            pstmt.setInt(2, userNum);

            int count = pstmt.executeUpdate();

            if (count == 0) {
                throw new IllegalStateException("CANCEL_NOT_ALLOWED");
            }

        } finally {
            DBUtil.executeClose(null, pstmt, conn);
        }
    }
    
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
     * 클럽장 기준 가입 신청 건수 조회.
     *
     * status:
     * 0 = 전체
     * 1 = PENDING
     * 2 = APPROVED
     * 3 = REJECTED
     * 4 = CANCELED
     *
     * keyword:
     * 신청자 닉네임 또는 아이디 검색
     */
    public int getLeaderJoinRequestCount(int leaderUserNum, int status, String keyword) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();

            sql.append("SELECT COUNT(*) ");
            sql.append("  FROM club_join_requests r ");
            sql.append("  JOIN clubs c ON c.club_num = r.club_num ");
            sql.append("  JOIN users u ON u.user_num = r.user_num ");
            sql.append(" WHERE c.status <> 3 ");
            sql.append("   AND ( ");
            sql.append("         c.user_num = ? ");
            sql.append("         OR EXISTS ( ");
            sql.append("              SELECT 1 ");
            sql.append("                FROM clubs_member lm ");
            sql.append("               WHERE lm.clubs_num = c.club_num ");
            sql.append("                 AND lm.user_num = ? ");
            sql.append("                 AND lm.status = 1 ");
            sql.append("                 AND lm.role = 2 ");
            sql.append("         ) ");
            sql.append("       ) ");

            if (isValidRequestStatus(status)) {
                sql.append("   AND r.status = ? ");
            }

            if (isNotBlank(keyword)) {
                sql.append("   AND (UPPER(u.nickname) LIKE ? OR UPPER(u.login_id) LIKE ?) ");
            }

            pstmt = conn.prepareStatement(sql.toString());

            int idx = 1;
            pstmt.setInt(idx++, leaderUserNum);
            pstmt.setInt(idx++, leaderUserNum);

            if (isValidRequestStatus(status)) {
                pstmt.setInt(idx++, status);
            }

            if (isNotBlank(keyword)) {
                String likeKeyword = "%" + keyword.trim().toUpperCase() + "%";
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
     * 클럽장 기준 가입 신청 목록 조회.
     *
     * 기본 화면에서는 status=1(PENDING)으로 호출하고,
     * 전체 보기에서는 status=0으로 호출하면 된다.
     */
    public List<ClubJoinRequestVO> getLeaderJoinRequestList(
            int leaderUserNum,
            int status,
            String keyword,
            int startRow,
            int endRow) throws Exception {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        List<ClubJoinRequestVO> list = new ArrayList<ClubJoinRequestVO>();

        try {
            conn = DBUtil.getConnection();

            StringBuilder inner = new StringBuilder();

            inner.append("SELECT r.request_id, ");
            inner.append("       r.user_num, ");
            inner.append("       r.club_num, ");
            inner.append("       r.status, ");
            inner.append("       r.requested_at, ");
            inner.append("       r.processed_at, ");
            inner.append("       r.reject_reason, ");
            inner.append("       r.request_message, ");

            inner.append("       c.name AS club_name, ");
            inner.append("       c.photo AS club_photo, ");
            inner.append("       c.region AS club_region, ");
            inner.append("       c.status AS club_status, ");
            inner.append("       c.tier_score AS club_tier_score, ");

            inner.append("       u.nickname AS user_nickname, ");
            inner.append("       u.profile_image AS user_profile_image, ");
            inner.append("       u.status AS user_status, ");
            inner.append("       u.tier_score AS user_tier_score, ");

            inner.append("       TO_CHAR(up.position) AS primary_position, ");

            inner.append("       NVL(myc.current_club_num, 0) AS current_club_num, ");
            inner.append("       curc.name AS current_club_name, ");

            inner.append("       NVL(stat.played_count, 0) AS played_count, ");
            inner.append("       NVL(stat.win_count, 0) AS win_count, ");
            inner.append("       NVL(stat.draw_count, 0) AS draw_count, ");
            inner.append("       NVL(stat.lose_count, 0) AS lose_count, ");
            inner.append("       CASE ");
            inner.append("         WHEN NVL(stat.played_count, 0) > 0 ");
            inner.append("         THEN ROUND(NVL(stat.win_count, 0) * 100 / stat.played_count, 1) ");
            inner.append("         ELSE 0 ");
            inner.append("       END AS win_rate, ");

            inner.append("       NVL(rec.goal_count, 0) AS goal_count, ");
            inner.append("       NVL(rec.assist_count, 0) AS assist_count, ");
            inner.append("       NVL(rec.yellow_cards, 0) AS yellow_cards, ");
            inner.append("       NVL(rec.red_cards, 0) AS red_cards, ");
            inner.append("       NVL(rec.goal_count, 0) + NVL(rec.assist_count, 0) AS attack_point, ");

            inner.append("       NVL(mom.mom_count, 0) AS mom_count, ");
            inner.append("       NVL(manner.manner_score, 0) AS manner_score ");

            inner.append("  FROM club_join_requests r ");
            inner.append("  JOIN clubs c ON c.club_num = r.club_num ");
            inner.append("  JOIN users u ON u.user_num = r.user_num ");

            /*
             * 주 포지션.
             * 혹시 주 포지션이 중복으로 들어간 데이터가 있어도 한 줄만 나오도록 MIN 사용.
             */
            inner.append("  LEFT JOIN ( ");
            inner.append("        SELECT user_num, MIN(position) AS position ");
            inner.append("          FROM User_Position ");
            inner.append("         WHERE is_primary = 1 ");
            inner.append("         GROUP BY user_num ");
            inner.append("  ) up ON up.user_num = u.user_num ");

            /*
             * 신청자가 현재 이미 소속된 클럽이 있는지 확인.
             * PENDING 신청인데 current_club_num이 있으면 승인 버튼을 막아야 한다.
             */
            inner.append("  LEFT JOIN ( ");
            inner.append("        SELECT user_num, MIN(clubs_num) AS current_club_num ");
            inner.append("          FROM clubs_member ");
            inner.append("         WHERE status = 1 ");
            inner.append("         GROUP BY user_num ");
            inner.append("  ) myc ON myc.user_num = u.user_num ");

            inner.append("  LEFT JOIN clubs curc ON curc.club_num = myc.current_club_num ");

            /*
             * 신청자 누적 승/무/패/경기수.
             * match_attendance.status = 2 참석
             * matches.status = 3 경기 완료
             */
            inner.append("  LEFT JOIN ( ");
            inner.append("        SELECT ma.user_num, ");
            inner.append("               COUNT(*) AS played_count, ");
            inner.append("               NVL(SUM(CASE ");
            inner.append("                     WHEN mr.home_score <> mr.away_score ");
            inner.append("                      AND NVL(mr.win_club, CASE WHEN mr.home_score > mr.away_score THEN m.home_num ELSE m.away_num END) = ma.club_num ");
            inner.append("                     THEN 1 ELSE 0 END), 0) AS win_count, ");
            inner.append("               NVL(SUM(CASE ");
            inner.append("                     WHEN mr.home_score = mr.away_score ");
            inner.append("                     THEN 1 ELSE 0 END), 0) AS draw_count, ");
            inner.append("               NVL(SUM(CASE ");
            inner.append("                     WHEN mr.home_score <> mr.away_score ");
            inner.append("                      AND NVL(mr.win_club, CASE WHEN mr.home_score > mr.away_score THEN m.home_num ELSE m.away_num END) <> ma.club_num ");
            inner.append("                     THEN 1 ELSE 0 END), 0) AS lose_count ");
            inner.append("          FROM match_attendance ma ");
            inner.append("          JOIN matches m ON m.match_num = ma.match_num ");
            inner.append("          JOIN match_results mr ON mr.match_num = m.match_num ");
            inner.append("         WHERE ma.status = 2 ");
            inner.append("           AND m.status = 3 ");
            inner.append("         GROUP BY ma.user_num ");
            inner.append("  ) stat ON stat.user_num = u.user_num ");

            /*
             * 신청자 누적 골/어시/카드.
             */
            inner.append("  LEFT JOIN ( ");
            inner.append("        SELECT mpr.user_num, ");
            inner.append("               NVL(SUM(mpr.goal), 0) AS goal_count, ");
            inner.append("               NVL(SUM(mpr.assist), 0) AS assist_count, ");
            inner.append("               NVL(SUM(mpr.yellow_cards), 0) AS yellow_cards, ");
            inner.append("               NVL(SUM(mpr.red_cards), 0) AS red_cards ");
            inner.append("          FROM match_player_records mpr ");
            inner.append("          JOIN matches m ON m.match_num = mpr.match_num ");
            inner.append("         WHERE m.status = 3 ");
            inner.append("         GROUP BY mpr.user_num ");
            inner.append("  ) rec ON rec.user_num = u.user_num ");

            /*
             * 신청자 MOM 선정 횟수.
             * 경기별 최다 득표자를 MOM으로 보고 집계.
             */
            inner.append("  LEFT JOIN ( ");
            inner.append("        SELECT target_user_num AS user_num, COUNT(*) AS mom_count ");
            inner.append("          FROM ( ");
            inner.append("                SELECT match_num, target_user_num ");
            inner.append("                  FROM ( ");
            inner.append("                        SELECT v.match_num, ");
            inner.append("                               v.target_user_num, ");
            inner.append("                               ROW_NUMBER() OVER ( ");
            inner.append("                                   PARTITION BY v.match_num ");
            inner.append("                                   ORDER BY v.vote_count DESC, v.target_user_num ASC ");
            inner.append("                               ) AS rn ");
            inner.append("                          FROM ( ");
            inner.append("                                SELECT mv.match_num, ");
            inner.append("                                       mv.target_user_num, ");
            inner.append("                                       COUNT(*) AS vote_count ");
            inner.append("                                  FROM mom_votes mv ");
            inner.append("                                  JOIN matches m ON m.match_num = mv.match_num ");
            inner.append("                                 WHERE m.status = 3 ");
            inner.append("                                 GROUP BY mv.match_num, mv.target_user_num ");
            inner.append("                               ) v ");
            inner.append("                       ) ");
            inner.append("                 WHERE rn = 1 ");
            inner.append("               ) ");
            inner.append("         GROUP BY target_user_num ");
            inner.append("  ) mom ON mom.user_num = u.user_num ");

            /*
             * 신청자 매너 점수.
             */
            inner.append("  LEFT JOIN ( ");
            inner.append("        SELECT mv.target_user_id AS user_num, ");
            inner.append("               COUNT(*) AS manner_score ");
            inner.append("          FROM manner_votes mv ");
            inner.append("          JOIN matches m ON m.match_num = mv.match_num ");
            inner.append("         WHERE m.status = 3 ");
            inner.append("         GROUP BY mv.target_user_id ");
            inner.append("  ) manner ON manner.user_num = u.user_num ");
            
            inner.append(" WHERE c.status <> 3 ");
            
            inner.append("   AND ( ");
            inner.append("         c.user_num = ? ");
            inner.append("         OR EXISTS ( ");
            inner.append("              SELECT 1 ");
            inner.append("                FROM clubs_member lm ");
            inner.append("               WHERE lm.clubs_num = c.club_num ");
            inner.append("                 AND lm.user_num = ? ");
            inner.append("                 AND lm.status = 1 ");
            inner.append("                 AND lm.role = 2 ");
            inner.append("         ) ");
            inner.append("       ) ");

            if (isValidRequestStatus(status)) {
                inner.append("   AND r.status = ? ");
            }

            if (isNotBlank(keyword)) {
                inner.append("   AND (UPPER(u.nickname) LIKE ? OR UPPER(u.login_id) LIKE ?) ");
            }

            inner.append(" ORDER BY r.requested_at DESC, r.request_id DESC ");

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
            pstmt.setInt(idx++, leaderUserNum);
            pstmt.setInt(idx++, leaderUserNum);

            if (isValidRequestStatus(status)) {
                pstmt.setInt(idx++, status);
            }

            if (isNotBlank(keyword)) {
                String likeKeyword = "%" + keyword.trim().toUpperCase() + "%";
                pstmt.setString(idx++, likeKeyword);
                pstmt.setString(idx++, likeKeyword);
            }

            pstmt.setInt(idx++, endRow);
            pstmt.setInt(idx++, startRow);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                ClubJoinRequestVO vo = new ClubJoinRequestVO();

                vo.setRequestId(rs.getInt("request_id"));
                vo.setUserNum(rs.getInt("user_num"));
                vo.setClubNum(rs.getInt("club_num"));
                vo.setStatus(rs.getInt("status"));
                vo.setRequestedAt(rs.getTimestamp("requested_at"));
                vo.setProcessedAt(rs.getTimestamp("processed_at"));
                vo.setRejectReason(rs.getString("reject_reason"));
                vo.setRequestMessage(rs.getString("request_message"));

                vo.setClubName(rs.getString("club_name"));
                vo.setClubPhoto(rs.getString("club_photo"));
                vo.setClubRegion(rs.getString("club_region"));
                vo.setClubStatus(rs.getInt("club_status"));
                vo.setClubTierScore(rs.getInt("club_tier_score"));

                vo.setUserNickname(rs.getString("user_nickname"));
                vo.setUserProfileImage(rs.getString("user_profile_image"));
                vo.setUserStatus(rs.getInt("user_status"));
                vo.setTierScore(rs.getInt("user_tier_score"));
                vo.setPrimaryPosition(rs.getString("primary_position"));

                vo.setCurrentClubNum(rs.getInt("current_club_num"));
                vo.setCurrentClubName(rs.getString("current_club_name"));

                vo.setPlayedCount(rs.getInt("played_count"));
                vo.setWinCount(rs.getInt("win_count"));
                vo.setDrawCount(rs.getInt("draw_count"));
                vo.setLoseCount(rs.getInt("lose_count"));
                vo.setWinRate(rs.getDouble("win_rate"));

                vo.setGoalCount(rs.getInt("goal_count"));
                vo.setAssistCount(rs.getInt("assist_count"));
                vo.setAttackPoint(rs.getInt("attack_point"));
                vo.setMomCount(rs.getInt("mom_count"));
                vo.setMannerScore(rs.getInt("manner_score"));

                vo.setYellowCards(rs.getInt("yellow_cards"));
                vo.setRedCards(rs.getInt("red_cards"));
                
             // 프로필 보기 모달용 신청자 누적 스탯 세팅
                fillApplicantStats(conn, vo);
                
                list.add(vo);
            }

            return list;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }
    
    /**
     * 클럽장 기준 상태별 가입 신청 건수 조회.
     *
     * 반환 Map key:
     * 0 = 전체
     * 1 = PENDING
     * 2 = APPROVED
     * 3 = REJECTED
     * 4 = CANCELED
     */
    public Map<Integer, Integer> getLeaderJoinRequestStatusCounts(int leaderUserNum, String keyword) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        Map<Integer, Integer> counts = new HashMap<Integer, Integer>();

        counts.put(Integer.valueOf(0), Integer.valueOf(0));
        counts.put(Integer.valueOf(1), Integer.valueOf(0));
        counts.put(Integer.valueOf(2), Integer.valueOf(0));
        counts.put(Integer.valueOf(3), Integer.valueOf(0));
        counts.put(Integer.valueOf(4), Integer.valueOf(0));

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();

            sql.append("SELECT r.status, COUNT(*) cnt ");
            sql.append("  FROM club_join_requests r ");
            sql.append("  JOIN clubs c ON c.club_num = r.club_num ");
            sql.append("  JOIN users u ON u.user_num = r.user_num ");
            sql.append(" WHERE c.status <> 3 ");
            sql.append("   AND ( ");
            sql.append("         c.user_num = ? ");
            sql.append("         OR EXISTS ( ");
            sql.append("              SELECT 1 ");
            sql.append("                FROM clubs_member lm ");
            sql.append("               WHERE lm.clubs_num = c.club_num ");
            sql.append("                 AND lm.user_num = ? ");
            sql.append("                 AND lm.status = 1 ");
            sql.append("                 AND lm.role = 2 ");
            sql.append("         ) ");
            sql.append("       ) ");

            if (isNotBlank(keyword)) {
                sql.append("   AND (UPPER(u.nickname) LIKE ? OR UPPER(u.login_id) LIKE ?) ");
            }

            sql.append(" GROUP BY r.status ");

            pstmt = conn.prepareStatement(sql.toString());

            int idx = 1;
            pstmt.setInt(idx++, leaderUserNum);
            pstmt.setInt(idx++, leaderUserNum);

            if (isNotBlank(keyword)) {
                String likeKeyword = "%" + keyword.trim().toUpperCase() + "%";
                pstmt.setString(idx++, likeKeyword);
                pstmt.setString(idx++, likeKeyword);
            }

            rs = pstmt.executeQuery();

            int total = 0;

            while (rs.next()) {
                int requestStatus = rs.getInt("status");
                int count = rs.getInt("cnt");

                counts.put(Integer.valueOf(requestStatus), Integer.valueOf(count));
                total += count;
            }

            counts.put(Integer.valueOf(0), Integer.valueOf(total));

            return counts;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }
    
    public Map<Integer, Integer> getLeaderJoinRequestStatusCounts(int leaderUserNum) throws Exception {
        return getLeaderJoinRequestStatusCounts(leaderUserNum, null);
    }
    
    /**
     * 클럽장 가입 신청 승인 처리.
     *
     * 트랜잭션 처리:
     * 1. 신청 건 잠금
     * 2. 신청자 상태 재검증
     * 3. 신청자 무소속 상태 재검증
     * 4. 신청 상태 APPROVED 변경
     * 5. clubs_member에 MEMBER로 등록
     * 6. 신청자의 다른 PENDING 신청 자동 CANCELED
     * 7. 알림 발송
     */
    public void approveJoinRequest(int leaderUserNum, int requestId) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            RequestProcessInfo info = getRequestForLeaderUpdate(conn, leaderUserNum, requestId);

            if (info == null) {
                throw new IllegalStateException("REQUEST_NOT_FOUND");
            }

            if (info.status != 1) {
                throw new IllegalStateException("REQUEST_ALREADY_PROCESSED");
            }

            int userStatus = getUserStatusForUpdate(conn, info.userNum);

            if (userStatus != 1) {
                throw new IllegalStateException("USER_NOT_ACTIVE");
            }

            if (getMyActiveClubNum(conn, info.userNum) > 0) {
                throw new IllegalStateException("USER_ALREADY_IN_CLUB");
            }
            
            if (isClubFullForUpdate(conn, info.clubNum)) {
                throw new IllegalStateException("CLUB_FULL");
            }

            /*
             * 1. 신청 상태 승인 처리
             */
            String updateRequestSql =
                "UPDATE club_join_requests " +
                "   SET status = 2, " +
                "       processed_at = SYSDATE, " +
                "       reject_reason = NULL " +
                " WHERE request_id = ? " +
                "   AND status = 1";

            pstmt = conn.prepareStatement(updateRequestSql);
            pstmt.setInt(1, requestId);

            int updated = pstmt.executeUpdate();

            if (updated == 0) {
                throw new IllegalStateException("REQUEST_ALREADY_PROCESSED");
            }

            close(pstmt);
            pstmt = null;

            /*
             * 2. 팀원 등록.
             * 기존 탈퇴 이력이 있으면 INSERT 대신 재활성화한다.
             */
            reactivateOrInsertClubMember(conn, info.clubNum, info.userNum);
            
            
            insertAttendanceForJoinedMember(conn, info.clubNum, info.userNum);
            /*
             * 3. 같은 사용자의 다른 대기 신청 자동 취소.
             * 1인 1팀 제약 때문에 승인 완료 후 다른 팀 신청은 대기 상태로 둘 수 없다.
             */
            String cancelOthersSql =
                "UPDATE club_join_requests " +
                "   SET status = 4, " +
                "       processed_at = SYSDATE " +
                " WHERE user_num = ? " +
                "   AND request_id <> ? " +
                "   AND status = 1";

            pstmt = conn.prepareStatement(cancelOthersSql);
            pstmt.setInt(1, info.userNum);
            pstmt.setInt(2, requestId);
            pstmt.executeUpdate();

            close(pstmt);
            pstmt = null;

            /*
             * 4. 신청자 알림
             */
            insertNotification(conn, info.userNum,
            	    "클럽 가입 승인",
            	    info.clubName + " 가입 신청이 승인되었습니다.",
            	    1,
            	    "/user/club/detail.do?clubNum=" + info.clubNum
            	);

            conn.commit();
            
            try {
                ClubDAO.getInstance().closeIfFull(info.clubNum);
            } catch (Exception ignored) {
                // 상태 변경 실패해도 승인 자체는 완료된 상태
            }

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
     * 해당 사용자가 특정 클럽에서 밴 당했는지 확인.
     * club_join_requests.status = 5 → 밴
     */
    public boolean isBanned(int userNum, int clubNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT COUNT(*) " +
                "  FROM club_join_requests " +
                " WHERE user_num  = ? " +
                "   AND club_num = ? " +
                "   AND status    = 5";   // 5 = 밴 (실제 상태값으로 변경하세요)

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            pstmt.setInt(2, clubNum);
            rs = pstmt.executeQuery();

            return rs.next() && rs.getInt(1) > 0;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }
    
    
    /**
     * 클럽장 가입 신청 거절 처리.
     *
     * 조건:
     * 1. 클럽장 본인 팀의 신청 건이어야 함
     * 2. PENDING 상태여야 함
     *
     * 처리:
     * status = 3(REJECTED)
     * reject_reason 저장
     * processed_at = SYSDATE
     */
    public void rejectJoinRequest(int leaderUserNum, int requestId, String rejectReason) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            RequestProcessInfo info = getRequestForLeaderUpdate(conn, leaderUserNum, requestId);

            if (info == null) {
                throw new IllegalStateException("REQUEST_NOT_FOUND");
            }

            if (info.status != 1) {
                throw new IllegalStateException("REQUEST_ALREADY_PROCESSED");
            }

            rejectReason = normalizeRejectReason(rejectReason);

            String sql =
                "UPDATE club_join_requests " +
                "   SET status = 3, " +
                "       processed_at = SYSDATE, " +
                "       reject_reason = ? " +
                " WHERE request_id = ? " +
                "   AND status = 1";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, rejectReason);
            pstmt.setInt(2, requestId);

            int updated = pstmt.executeUpdate();

            if (updated == 0) {
                throw new IllegalStateException("REQUEST_ALREADY_PROCESSED");
            }

            close(pstmt);
            pstmt = null;

            String content;

            if (rejectReason != null && rejectReason.length() > 0) {
                content = info.clubName + " 가입 신청이 거절되었습니다. 사유: " + rejectReason;
            } else {
                content = info.clubName + " 가입 신청이 거절되었습니다.";
            }

            insertNotification(conn, info.userNum,
            	    "클럽 가입 거절",
            	    content,
            	    1,
            	    "/user/club/list.do"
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

    private int getMyActiveClubNum(Connection conn, int userNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT cm.clubs_num " +
                "  FROM clubs_member cm " +
                "  JOIN clubs c ON c.club_num = cm.clubs_num " +
                " WHERE cm.user_num = ? " +
                "   AND cm.status = 1 " +
                "   AND c.status <> 3 " +
                "   AND ROWNUM = 1";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt("clubs_num");
            }

            return 0;
        } finally {
            close(rs);
            close(pstmt);
        }
    }

    private boolean hasPendingRequest(Connection conn, int userNum, int clubNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT COUNT(*) " +
                "  FROM club_join_requests " +
                " WHERE user_num = ? " +
                "   AND club_num = ? " +
                "   AND status = 1";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            pstmt.setInt(2, clubNum);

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

    private boolean hasKickedHistory(Connection conn, int userNum, int clubNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT COUNT(*) " +
                "  FROM clubs_member " +
                " WHERE user_num = ? " +
                "   AND clubs_num = ? " +
                "   AND status = 3";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            pstmt.setInt(2, clubNum);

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
    
    private boolean isClubFull(Connection conn, int clubNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT c.max_number, " +
                "       (SELECT COUNT(*) " +
                "          FROM clubs_member cm " +
                "         WHERE cm.clubs_num = c.club_num " +
                "           AND cm.status = 1) AS current_count " +
                "  FROM clubs c " +
                " WHERE c.club_num = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, clubNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                int maxNumber = rs.getInt("max_number");
                int currentCount = rs.getInt("current_count");

                return maxNumber > 0 && currentCount >= maxNumber;
            }

            return false;

        } finally {
            close(rs);
            close(pstmt);
        }
    }

    private ClubInfo getClubInfo(Connection conn, int clubNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT club_num, user_num, name, status " +
                "  FROM clubs " +
                " WHERE club_num = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, clubNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                ClubInfo info = new ClubInfo();

                info.clubNum = rs.getInt("club_num");
                info.leaderUserNum = rs.getInt("user_num");
                info.clubName = rs.getString("name");
                info.status = rs.getInt("status");

                return info;
            }

            return null;
        } finally {
            close(rs);
            close(pstmt);
        }
    }

    private void insertNotification(Connection conn, int userNum, String title, String content, int type,  String linkUrl) throws Exception {
        PreparedStatement pstmt = null;

        try {
        	String sql =
        	        "INSERT INTO notification ( " +
        	        "    notification_num, user_num, title, content, notification_type, is_read, created_at, link_url " +
        	        ") VALUES ( " +
        	        "    notification_seq.NEXTVAL, ?, ?, ?, ?, 0, SYSDATE, ? " +
        	        ")";

        	pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            pstmt.setString(2, title);
            pstmt.setString(3, content);
            pstmt.setInt(4, type);
            pstmt.setString(5, linkUrl);
            pstmt.executeUpdate();

        } finally {
            close(pstmt);
        }
    }
    
    /**
     * 클럽장 권한으로 처리할 수 있는 가입 신청 건 조회.
     * 승인/거절 처리 중 같은 신청 건이 동시에 처리되지 않도록 FOR UPDATE 사용.
     */
    private RequestProcessInfo getRequestForLeaderUpdate(Connection conn, int leaderUserNum, int requestId) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT r.request_id, " +
                "       r.user_num, " +
                "       r.club_num, " +
                "       r.status, " +
                "       c.name AS club_name, " +
                "       u.nickname AS user_nickname " +
                "  FROM club_join_requests r " +
                "  JOIN clubs c ON c.club_num = r.club_num " +
                "  JOIN users u ON u.user_num = r.user_num " +
                " WHERE r.request_id = ? " +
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
                "       ) " +
                " FOR UPDATE OF r.status";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, requestId);
            pstmt.setInt(2, leaderUserNum);
            pstmt.setInt(3, leaderUserNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                RequestProcessInfo info = new RequestProcessInfo();

                info.requestId = rs.getInt("request_id");
                info.userNum = rs.getInt("user_num");
                info.clubNum = rs.getInt("club_num");
                info.status = rs.getInt("status");
                info.clubName = rs.getString("club_name");
                info.userNickname = rs.getString("user_nickname");

                return info;
            }

            return null;

        } finally {
            close(rs);
            close(pstmt);
        }
    }
    
    /**
     * 신청자 계정 상태 잠금 조회.
     * ACTIVE가 아니면 승인 불가.
     */
    private int getUserStatusForUpdate(Connection conn, int userNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT status " +
                "  FROM users " +
                " WHERE user_num = ? " +
                " FOR UPDATE";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt("status");
            }

            return 0;

        } finally {
            close(rs);
            close(pstmt);
        }
    }

    /**
     * 클럽 멤버 등록.
     *
     * 기존에 탈퇴 이력이 있는 경우:
     * - 같은 clubs_num + user_num 행을 status=1, role=1로 재활성화
     *
     * 기존 이력이 없는 경우:
     * - 새로 INSERT
     *
     * 강퇴 이력(status=3)은 가입 신청 단계에서 이미 차단하는 것이 원칙이다.
     */
    private void reactivateOrInsertClubMember(Connection conn, int clubNum, int userNum) throws Exception {
        PreparedStatement pstmt = null;

        try {
            String updateSql =
                "UPDATE clubs_member " +
                "   SET status = 1, " +
                "       role = 1 " +
                " WHERE clubs_num = ? " +
                "   AND user_num = ? " +
                "   AND status <> 3";

            pstmt = conn.prepareStatement(updateSql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, userNum);

            int updated = pstmt.executeUpdate();

            close(pstmt);
            pstmt = null;

            if (updated > 0) {
                return;
            }

            String insertSql =
                "INSERT INTO clubs_member ( " +
                "    clubs_num, user_num, status, role " +
                ") VALUES ( " +
                "    ?, ?, 1, 1 " +
                ")";

            pstmt = conn.prepareStatement(insertSql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, userNum);

            pstmt.executeUpdate();

        } finally {
            close(pstmt);
        }
    }
    
    
    
    private String normalizeRejectReason(String rejectReason) {
        if (rejectReason == null) {
            return "";
        }

        rejectReason = rejectReason.trim();

        if (rejectReason.length() > 200) {
            throw new IllegalArgumentException("REJECT_REASON_TOO_LONG");
        }

        return rejectReason;
    }
    
    private boolean isValidRequestStatus(int status) {
        return status >= 1 && status <= 4;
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

    private static class RequestProcessInfo {
        int requestId;
        int userNum;
        int clubNum;
        int status;
        String clubName;
        String userNickname;
    }
    
    private static class ClubInfo {
        int clubNum;
        int leaderUserNum;
        String clubName;
        int status;
    }
    
    
    
    // 클럽 가입 승인된 유저를 해당 클럽의 진행중 매치에 참가 대기로 추가
    private void insertAttendanceForJoinedMember(Connection conn, int clubNum, int userNum) throws Exception {
        PreparedStatement pstmt = null;
        String sql = null;

        try {
            sql = """
                INSERT INTO match_attendance
                    (roster_num, match_num, club_num, user_num, status)
                SELECT
                    match_attendance_seq.NEXTVAL,
                    m.match_num,
                    ?,
                    ?,
                    1
                FROM matches m
                WHERE m.status IN (1, 2)
                  AND (
                        m.home_num = ?
                        OR m.away_num = ?
                      )
                  AND NOT EXISTS (
                        SELECT 1
                        FROM match_attendance a
                        WHERE a.match_num = m.match_num
                          AND a.user_num = ?
                      )
                """;

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, userNum);
            pstmt.setInt(3, clubNum);
            pstmt.setInt(4, clubNum);
            pstmt.setInt(5, userNum);

            pstmt.executeUpdate();

        } finally {
            close(pstmt);
        }
    }
    
    private boolean isClubFullForUpdate(Connection conn, int clubNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT c.max_number, " +
                "       (SELECT COUNT(*) " +
                "          FROM clubs_member cm " +
                "         WHERE cm.clubs_num = c.club_num " +
                "           AND cm.status = 1) AS current_count " +
                "  FROM clubs c " +
                " WHERE c.club_num = ? " +
                " FOR UPDATE";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, clubNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                int maxNumber = rs.getInt("max_number");
                int currentCount = rs.getInt("current_count");

                return maxNumber > 0 && currentCount >= maxNumber;
            }

            return true;

        } finally {
            close(rs);
            close(pstmt);
        }
    }
    
    /**
     * 클럽장 가입 신청 관리 > 프로필 보기 모달용 신청자 누적 스탯 세팅.
     *
     * 집계 기준:
     * - 경기 수/승무패: match_attendance.status = 2, matches.status = 3
     * - 골/어시/카드: match_player_records + 완료 경기
     * - MOM: 완료 경기에서 받은 MOM 투표 수
     * - 매너: 완료 경기에서 받은 매너 투표 수
     */
    private void fillApplicantStats(Connection conn, ClubJoinRequestVO vo) throws Exception {
        if (vo == null || vo.getUserNum() <= 0) {
            return;
        }

        fillApplicantMatchStats(conn, vo);
        fillApplicantRecordStats(conn, vo);
        fillApplicantMomStats(conn, vo);
        fillApplicantMannerStats(conn, vo);

        vo.setAttackPoint(vo.getGoalCount() + vo.getAssistCount());

        if (vo.getPlayedCount() > 0) {
            double rate = Math.round((vo.getWinCount() * 1000.0) / vo.getPlayedCount()) / 10.0;
            vo.setWinRate(rate);
        } else {
            vo.setWinRate(0.0);
        }
    }

    private void fillApplicantMatchStats(Connection conn, ClubJoinRequestVO vo) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT COUNT(*) AS played_count, " +
                "       NVL(SUM(CASE " +
                "                 WHEN mr.home_score = mr.away_score " +
                "                 THEN 1 ELSE 0 END), 0) AS draw_count, " +
                "       NVL(SUM(CASE " +
                "                 WHEN mr.home_score <> mr.away_score " +
                "                  AND NVL(mr.win_club, " +
                "                          CASE WHEN mr.home_score > mr.away_score " +
                "                               THEN m.home_num ELSE m.away_num END) = ma.club_num " +
                "                 THEN 1 ELSE 0 END), 0) AS win_count, " +
                "       NVL(SUM(CASE " +
                "                 WHEN mr.home_score <> mr.away_score " +
                "                  AND NVL(mr.win_club, " +
                "                          CASE WHEN mr.home_score > mr.away_score " +
                "                               THEN m.home_num ELSE m.away_num END) <> ma.club_num " +
                "                 THEN 1 ELSE 0 END), 0) AS lose_count " +
                "  FROM match_attendance ma " +
                "  JOIN matches m ON m.match_num = ma.match_num " +
                "  JOIN match_results mr ON mr.match_num = ma.match_num " +
                " WHERE ma.user_num = ? " +
                "   AND ma.status = 2 " +
                "   AND m.status = 3";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, vo.getUserNum());

            rs = pstmt.executeQuery();

            if (rs.next()) {
                vo.setPlayedCount(rs.getInt("played_count"));
                vo.setWinCount(rs.getInt("win_count"));
                vo.setDrawCount(rs.getInt("draw_count"));
                vo.setLoseCount(rs.getInt("lose_count"));
            }

        } finally {
            close(rs);
            close(pstmt);
        }
    }

    private void fillApplicantRecordStats(Connection conn, ClubJoinRequestVO vo) throws Exception {
        /*
         * DB마다 경고 컬럼명이 yellow_cards 또는 yello_cards로 다를 수 있어서
         * 먼저 yellow_cards로 조회하고, 실패하면 yello_cards로 재시도한다.
         */
        try {
            fillApplicantRecordStatsByCardColumn(conn, vo, "yellow_cards");
        } catch (SQLException e) {
            fillApplicantRecordStatsByCardColumn(conn, vo, "yello_cards");
        }
    }

    private void fillApplicantRecordStatsByCardColumn(
            Connection conn,
            ClubJoinRequestVO vo,
            String yellowColumnName) throws Exception {

        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT NVL(SUM(mpr.goal), 0) AS goal_count, " +
                "       NVL(SUM(mpr.assist), 0) AS assist_count, " +
                "       NVL(SUM(mpr." + yellowColumnName + "), 0) AS yellow_cards, " +
                "       NVL(SUM(mpr.red_cards), 0) AS red_cards " +
                "  FROM match_player_records mpr " +
                "  JOIN matches m ON m.match_num = mpr.match_num " +
                " WHERE mpr.user_num = ? " +
                "   AND m.status = 3";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, vo.getUserNum());

            rs = pstmt.executeQuery();

            if (rs.next()) {
                vo.setGoalCount(rs.getInt("goal_count"));
                vo.setAssistCount(rs.getInt("assist_count"));
                vo.setYellowCards(rs.getInt("yellow_cards"));
                vo.setRedCards(rs.getInt("red_cards"));
            }

        } finally {
            close(rs);
            close(pstmt);
        }
    }

    private void fillApplicantMomStats(Connection conn, ClubJoinRequestVO vo) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT COUNT(*) AS mom_count " +
                "  FROM mom_votes mv " +
                "  JOIN matches m ON m.match_num = mv.match_num " +
                " WHERE mv.target_user_num = ? " +
                "   AND m.status = 3";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, vo.getUserNum());

            rs = pstmt.executeQuery();

            if (rs.next()) {
                vo.setMomCount(rs.getInt("mom_count"));
            }

        } finally {
            close(rs);
            close(pstmt);
        }
    }

    private void fillApplicantMannerStats(Connection conn, ClubJoinRequestVO vo) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT COUNT(*) AS manner_score " +
                "  FROM manner_votes mv " +
                "  JOIN matches m ON m.match_num = mv.match_num " +
                " WHERE mv.target_user_id = ? " +
                "   AND m.status = 3";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, vo.getUserNum());

            rs = pstmt.executeQuery();

            if (rs.next()) {
                vo.setMannerScore(rs.getInt("manner_score"));
            }

        } finally {
            close(rs);
            close(pstmt);
        }
    }
}