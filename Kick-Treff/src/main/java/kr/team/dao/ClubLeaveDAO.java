package kr.team.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.team.vo.ClubLeaveInfoVO;
import kr.team.vo.ClubLeaveMatchVO;
import kr.util.DBUtil;

/**
 * 클럽 탈퇴 DAO.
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
 * matches.status
 * 1 = RECRUITING
 * 2 = MATCHED / CONFIRMED
 * 3 = COMPLETED
 * 4 = CANCELED
 *
 * match_attendance.status
 * 1 = 미응답
 * 2 = 참석 확정
 * 3 = 참석 취소
 */
public class ClubLeaveDAO {

    private static ClubLeaveDAO instance = new ClubLeaveDAO();

    public static ClubLeaveDAO getInstance() {
        return instance;
    }

    private ClubLeaveDAO() {}

    /**
     * 로그인 사용자의 현재 활동중인 클럽 번호 조회.
     *
     * 반환:
     * - 활동중 소속 클럽이 있으면 club_num
     * - 없으면 0
     */
    public int getMyActiveClubNum(int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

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
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 클럽 탈퇴 화면 정보 조회.
     *
     * 조회 항목:
     * - 현재 소속 클럽 정보
     * - 내 멤버 역할/상태
     * - 팀장 정보
     * - 활동중 팀원 수
     * - 예정/진행 매치 참석 확정 목록
     */
    public ClubLeaveInfoVO getLeaveInfo(int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT cm.clubs_num, " +
                "       cm.user_num, " +
                "       cm.created_at AS joined_at, " +
                "       cm.status AS member_status, " +
                "       cm.role AS member_role, " +
                "       c.name AS club_name, " +
                "       c.photo AS club_photo, " +
                "       c.region AS club_region, " +
                "       c.status AS club_status, " +
                "       u.nickname AS user_nickname, " +
                "       leader.user_num AS leader_user_num, " +
                "       leader.nickname AS leader_nickname, " +
                "       NVL(( " +
                "           SELECT COUNT(*) " +
                "             FROM clubs_member cm2 " +
                "            WHERE cm2.clubs_num = cm.clubs_num " +
                "              AND cm2.status = 1 " +
                "       ), 0) AS active_member_count " +
                "  FROM clubs_member cm " +
                "  JOIN clubs c ON c.club_num = cm.clubs_num " +
                "  JOIN users u ON u.user_num = cm.user_num " +
                "  LEFT JOIN users leader ON leader.user_num = c.user_num " +
                " WHERE cm.user_num = ? " +
                "   AND cm.status = 1 " +
                "   AND c.status <> 3 " +
                "   AND ROWNUM = 1";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);

            rs = pstmt.executeQuery();

            if (!rs.next()) {
                return null;
            }

            ClubLeaveInfoVO vo = new ClubLeaveInfoVO();

            vo.setClubNum(rs.getInt("clubs_num"));
            vo.setUserNum(rs.getInt("user_num"));
            vo.setJoinedAt(rs.getTimestamp("joined_at"));
            vo.setMemberStatus(rs.getInt("member_status"));
            vo.setMemberRole(rs.getInt("member_role"));

            vo.setClubName(rs.getString("club_name"));
            vo.setClubPhoto(rs.getString("club_photo"));
            vo.setClubRegion(rs.getString("club_region"));
            vo.setClubStatus(rs.getInt("club_status"));

            vo.setUserNickname(rs.getString("user_nickname"));
            vo.setLeaderUserNum(rs.getInt("leader_user_num"));
            vo.setLeaderNickname(rs.getString("leader_nickname"));
            vo.setActiveMemberCount(rs.getInt("active_member_count"));

            close(rs);
            close(pstmt);
            rs = null;
            pstmt = null;

            vo.setUpcomingMatchList(
                    getUpcomingConfirmedMatchList(
                            conn,
                            userNum,
                            vo.getClubNum()
                    )
            );

            return vo;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 탈퇴 전 경고용 예정/진행 매치 목록 조회.
     *
     * 조건:
     * - 사용자가 해당 클럽 소속으로 참석 확정 상태
     * - 매치 상태가 모집중 또는 확정 상태
     * - 예약일이 오늘 이후이거나 예약일 정보가 없는 경우
     */
    public List<ClubLeaveMatchVO> getUpcomingConfirmedMatchList(
            int userNum,
            int clubNum) throws Exception {

        Connection conn = null;

        try {
            conn = DBUtil.getConnection();
            return getUpcomingConfirmedMatchList(conn, userNum, clubNum);

        } finally {
            DBUtil.executeClose(null, null, conn);
        }
    }

    /**
     * 클럽 탈퇴 처리.
     *
     * 조건:
     * 1. 로그인 사용자 본인의 활동중 소속 클럽이어야 함
     * 2. 일반 팀원이어야 함
     * 3. 팀장은 탈퇴 불가
     *
     * 처리:
     * 1. clubs_member.status = 2(LEFT)
     * 2. 예정/진행 매치 참석 확정 상태를 참석 취소로 변경
     * 3. 팀장에게 알림 발송
     *
     * 데이터 보존 정책에 따라 DELETE는 사용하지 않는다.
     */
    public void leaveClub(int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            MemberLeaveProcessInfo info = getMyMembershipForUpdate(conn, userNum);

            if (info == null) {
                throw new IllegalStateException("NOT_IN_CLUB");
            }

            if (info.memberStatus != 1) {
                throw new IllegalStateException("NOT_ACTIVE_MEMBER");
            }

            if (info.memberRole == 2) {
                throw new IllegalStateException("LEADER_CANNOT_LEAVE");
            }

            if (info.memberRole != 1) {
                throw new IllegalStateException("ONLY_MEMBER_CAN_LEAVE");
            }

            /*
             * 1. 클럽 탈퇴 처리.
             * Soft Delete 원칙에 따라 레코드를 삭제하지 않고 LEFT 상태로 변경한다.
             */
            String leaveSql =
                "UPDATE clubs_member " +
                "   SET status = 2 " +
                " WHERE clubs_num = ? " +
                "   AND user_num = ? " +
                "   AND status = 1 " +
                "   AND role = 1";

            pstmt = conn.prepareStatement(leaveSql);
            pstmt.setInt(1, info.clubNum);
            pstmt.setInt(2, userNum);

            int updated = pstmt.executeUpdate();

            if (updated == 0) {
                throw new IllegalStateException("LEAVE_FAILED");
            }

            close(pstmt);
            pstmt = null;

            /*
             * 2. 예정/진행 매치 참석 확정 자동 취소.
             *
             * 요구사항은 화면에서 경고 후 진행 가능하도록 되어 있다.
             * 실제 탈퇴 후에는 더 이상 해당 클럽 소속 참석자로 유지될 수 없으므로,
             * 데이터 정합성을 위해 참석 확정 상태를 취소 상태로 바꾼다.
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
            pstmt.setInt(1, info.clubNum);
            pstmt.setInt(2, userNum);
            pstmt.executeUpdate();

            close(pstmt);
            pstmt = null;

            /*
             * 3. 팀장에게 알림 발송.
             */
            if (info.leaderUserNum > 0 && info.leaderUserNum != userNum) {
                insertNotification(
                        conn,
                        info.leaderUserNum,
                        "클럽 탈퇴 알림",
                        info.userNickname + "님이 " + info.clubName + "에서 탈퇴했습니다.",
                        1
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

            DBUtil.executeClose(null, pstmt, conn);
        }
    }

    /**
     * 탈퇴 화면 경고용 예정/진행 매치 목록 조회 내부 메서드.
     */
    private List<ClubLeaveMatchVO> getUpcomingConfirmedMatchList(
            Connection conn,
            int userNum,
            int clubNum) throws Exception {

        PreparedStatement pstmt = null;
        ResultSet rs = null;

        List<ClubLeaveMatchVO> list = new ArrayList<ClubLeaveMatchVO>();

        try {
            String sql =
                "SELECT ma.match_num, " +
                "       ma.club_num, " +
                "       ma.status AS attendance_status, " +
                "       m.match_title, " +
                "       m.home_num, " +
                "       m.away_num, " +
                "       m.status AS match_status, " +
                "       c.name AS club_name, " +
                "       opponent.club_num AS opponent_club_num, " +
                "       opponent.name AS opponent_club_name, " +
                "       sr.res_date, " +
                "       sr.res_time, " +
                "       s.stadium_num, " +
                "       s.name AS stadium_name, " +
                "       s.address AS stadium_address " +
                "  FROM match_attendance ma " +
                "  JOIN matches m ON m.match_num = ma.match_num " +
                "  JOIN clubs c ON c.club_num = ma.club_num " +
                "  LEFT JOIN clubs opponent " +
                "    ON opponent.club_num = CASE " +
                "                            WHEN m.home_num = ma.club_num THEN m.away_num " +
                "                            ELSE m.home_num " +
                "                          END " +
                "  LEFT JOIN stadium_reservations sr ON sr.res_num = m.res_num " +
                "  LEFT JOIN stadiums s ON s.stadium_num = sr.stadium_num " +
                " WHERE ma.user_num = ? " +
                "   AND ma.club_num = ? " +
                "   AND ma.status = 2 " +
                "   AND m.status IN (1, 2) " +
                "   AND (sr.res_date IS NULL OR sr.res_date >= TRUNC(SYSDATE)) " +
                " ORDER BY sr.res_date ASC, sr.res_time ASC, ma.match_num ASC";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            pstmt.setInt(2, clubNum);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                ClubLeaveMatchVO vo = new ClubLeaveMatchVO();

                vo.setMatchNum(rs.getInt("match_num"));
                vo.setMatchTitle(rs.getString("match_title"));

                vo.setClubNum(rs.getInt("club_num"));
                vo.setClubName(rs.getString("club_name"));

                vo.setOpponentClubNum(rs.getInt("opponent_club_num"));
                vo.setOpponentClubName(rs.getString("opponent_club_name"));

                vo.setStadiumNum(rs.getInt("stadium_num"));
                vo.setStadiumName(rs.getString("stadium_name"));
                vo.setStadiumAddress(rs.getString("stadium_address"));

                vo.setMatchDate(rs.getTimestamp("res_date"));
                vo.setMatchTime(rs.getString("res_time"));

                vo.setMatchStatus(rs.getInt("match_status"));
                vo.setAttendanceStatus(rs.getInt("attendance_status"));

                list.add(vo);
            }

            return list;

        } finally {
            close(rs);
            close(pstmt);
        }
    }

    /**
     * 탈퇴 처리 대상 멤버십 조회 + 잠금.
     * 동시에 같은 사용자의 탈퇴/강퇴/권한 변경이 처리되지 않도록 FOR UPDATE를 사용한다.
     */
    private MemberLeaveProcessInfo getMyMembershipForUpdate(
            Connection conn,
            int userNum) throws Exception {

        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT cm.clubs_num, " +
                "       cm.user_num, " +
                "       cm.status AS member_status, " +
                "       cm.role AS member_role, " +
                "       c.name AS club_name, " +
                "       c.user_num AS leader_user_num, " +
                "       u.nickname AS user_nickname " +
                "  FROM clubs_member cm " +
                "  JOIN clubs c ON c.club_num = cm.clubs_num " +
                "  JOIN users u ON u.user_num = cm.user_num " +
                " WHERE cm.user_num = ? " +
                "   AND cm.status = 1 " +
                "   AND c.status <> 3 " +
                " FOR UPDATE OF cm.status";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                MemberLeaveProcessInfo info = new MemberLeaveProcessInfo();

                info.clubNum = rs.getInt("clubs_num");
                info.userNum = rs.getInt("user_num");
                info.memberStatus = rs.getInt("member_status");
                info.memberRole = rs.getInt("member_role");
                info.clubName = rs.getString("club_name");
                info.leaderUserNum = rs.getInt("leader_user_num");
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

    private void close(AutoCloseable ac) {
        if (ac != null) {
            try {
                ac.close();
            } catch (Exception ignored) {}
        }
    }

    private static class MemberLeaveProcessInfo {
        int clubNum;
        int userNum;
        int memberStatus;
        int memberRole;
        int leaderUserNum;
        String clubName;
        String userNickname;
    }
}