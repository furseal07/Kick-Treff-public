package kr.users.dao;

import java.security.SecureRandom;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.UUID;

import org.mindrot.jbcrypt.BCrypt;

import kr.users.vo.UserWithdrawalInfoVO;
import kr.util.DBUtil;

/**
 * USR-MYP-03 회원 탈퇴 DAO.
 *
 * 처리 원칙:
 * - 회원 레코드는 삭제하지 않고 USERS.status = 3(DELETED)로 변경한다.
 * - login_id는 유지하여 동일 ID 재가입을 막는다.
 * - 개인정보는 NOT NULL/UNIQUE 제약을 고려해 NULL 대신 마스킹 값을 사용한다.
 * - 일반 팀원은 clubs_member.status = 2(LEFT)로 자동 탈퇴 처리한다.
 * - 예정/진행 매치 참석 확정은 match_attendance.status = 3으로 자동 취소한다.
 */
public class UserWithdrawalDAO {
    private static final int USER_STATUS_ACTIVE = 1;
    private static final int USER_STATUS_DELETED = 3;

    private static final int ROLE_REF = 3;
    private static final int ROLE_ADMIN = 9;

    private static final int CLUB_MEMBER_ACTIVE = 1;
    private static final int CLUB_MEMBER_LEFT = 2;

    private static final int CLUB_ROLE_MEMBER = 1;
    private static final int CLUB_ROLE_LEADER = 2;

    private static final int MATCH_STATUS_RECRUITING = 1;
    private static final int MATCH_STATUS_CONFIRMED = 2;

    private static final int ATTENDANCE_CONFIRMED = 2;
    private static final int ATTENDANCE_CANCELED = 3;

    private static final SecureRandom RANDOM = new SecureRandom();

    private static final UserWithdrawalDAO instance = new UserWithdrawalDAO();

    public static UserWithdrawalDAO getInstance() {
        return instance;
    }

    private UserWithdrawalDAO() {}

    /**
     * 마이페이지 탈퇴 모달에서 경고/차단 상태를 보여주기 위한 정보 조회.
     */
    public UserWithdrawalInfoVO getWithdrawalInfo(int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                    "SELECT u.user_num, " +
                    "       u.role AS user_role, " +
                    "       u.status AS user_status, " +
                    "       ac.clubs_num, " +
                    "       ac.club_role, " +
                    "       ac.club_name " +
                    "  FROM users u " +
                    "  LEFT JOIN ( " +
                    "       SELECT cm.user_num, " +
                    "              cm.clubs_num, " +
                    "              cm.role AS club_role, " +
                    "              c.name AS club_name " +
                    "         FROM clubs_member cm " +
                    "         JOIN clubs c ON c.club_num = cm.clubs_num " +
                    "        WHERE cm.status = ? " +
                    "          AND c.status <> 3 " +
                    "  ) ac ON ac.user_num = u.user_num " +
                    " WHERE u.user_num = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, CLUB_MEMBER_ACTIVE);
            pstmt.setInt(2, userNum);

            rs = pstmt.executeQuery();

            if (!rs.next()) {
                return null;
            }

            UserWithdrawalInfoVO info = new UserWithdrawalInfoVO();
            info.setUserNum(rs.getInt("user_num"));
            info.setUserRole(rs.getInt("user_role"));
            info.setUserStatus(rs.getInt("user_status"));

            int clubNum = rs.getInt("clubs_num");

            if (!rs.wasNull()) {
                info.setClubNum(clubNum);
                info.setClubRole(rs.getInt("club_role"));
                info.setClubName(rs.getString("club_name"));
                info.setActiveMatchCount(countActiveAttendance(conn, userNum, clubNum));
            }

            return info;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 회원 탈퇴 처리.
     *
     * @param userNum 로그인 사용자 번호
     * @param rawPassword 사용자가 재입력한 현재 비밀번호
     * @param confirmActiveMatches 예정/진행 매치 참석 자동 취소 동의 여부
     * @return 탈퇴 전 프로필 이미지 경로. Action에서 물리 파일 정리에 사용.
     */
    public String withdrawUser(int userNum, String rawPassword, boolean confirmActiveMatches) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        String oldProfileImage = null;

        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            UserAccount account = getAccountForUpdate(conn, userNum);

            if (account == null) {
                throw new IllegalStateException("USER_NOT_FOUND");
            }

            if (account.status != USER_STATUS_ACTIVE) {
                throw new IllegalStateException("USER_NOT_ACTIVE");
            }

            if (account.role == ROLE_REF) {
                throw new IllegalStateException("REF_CANNOT_WITHDRAW");
            }

            if (account.role == ROLE_ADMIN) {
                throw new IllegalStateException("ADMIN_CANNOT_WITHDRAW");
            }

            if (rawPassword == null || rawPassword.trim().length() == 0) {
                throw new IllegalStateException("PASSWORD_REQUIRED");
            }

            if (!checkPassword(rawPassword, account.passwordHash)) {
                throw new IllegalStateException("PASSWORD_MISMATCH");
            }

            oldProfileImage = account.profileImage;

            Membership membership = getActiveMembershipForUpdate(conn, userNum);

            if (membership != null) {
                if (membership.clubRole == CLUB_ROLE_LEADER) {
                    throw new IllegalStateException("LEADER_CANNOT_WITHDRAW");
                }

                if (membership.clubRole != CLUB_ROLE_MEMBER) {
                    throw new IllegalStateException("INVALID_CLUB_ROLE");
                }

                int activeMatchCount = countActiveAttendance(conn, userNum, membership.clubNum);

                if (activeMatchCount > 0 && !confirmActiveMatches) {
                    throw new IllegalStateException("MATCH_CONFIRM_REQUIRED");
                }

                cancelActiveAttendance(conn, userNum, membership.clubNum);
                leaveClub(conn, userNum, membership.clubNum);
                notifyLeader(conn, membership, account.nickname);
            }

            cancelPendingClubJoinRequests(conn, userNum);

            String deletedNickname = createUniqueDeletedNickname(conn, userNum);
            String maskedEmail = "deleted_user_" + userNum + "@kicktreff.local";
            String randomPasswordHash = BCrypt.hashpw(UUID.randomUUID().toString(), BCrypt.gensalt());

            String sql =
                    "UPDATE users " +
                    "   SET status = ?, " +
                    "       nickname = ?, " +
                    "       name = ?, " +
                    "       email = ?, " +
                    "       phone = ?, " +
                    "       zipcode = ?, " +
                    "       address_basic = ?, " +
                    "       address_detail = ?, " +
                    "       profile_image = NULL, " +
                    "       passwd = ?, " +
                    "       suspended_until = NULL, " +
                    "       updated_at = SYSDATE " +
                    " WHERE user_num = ? " +
                    "   AND status = ?";

            pstmt = conn.prepareStatement(sql);

            int cnt = 0;
            pstmt.setInt(++cnt, USER_STATUS_DELETED);
            pstmt.setString(++cnt, deletedNickname);
            pstmt.setString(++cnt, "탈퇴회원");
            pstmt.setString(++cnt, maskedEmail);
            pstmt.setString(++cnt, "000-0000-0000");
            pstmt.setString(++cnt, "00000");
            pstmt.setString(++cnt, "탈퇴회원");
            pstmt.setString(++cnt, "개인정보 마스킹 완료");
            pstmt.setString(++cnt, randomPasswordHash);
            pstmt.setInt(++cnt, userNum);
            pstmt.setInt(++cnt, USER_STATUS_ACTIVE);

            int updated = pstmt.executeUpdate();

            if (updated == 0) {
                throw new IllegalStateException("WITHDRAW_FAILED");
            }

            conn.commit();

            return oldProfileImage;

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

    private UserAccount getAccountForUpdate(Connection conn, int userNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                    "SELECT user_num, passwd, nickname, profile_image, role, status " +
                    "  FROM users " +
                    " WHERE user_num = ? " +
                    " FOR UPDATE";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);

            rs = pstmt.executeQuery();

            if (!rs.next()) {
                return null;
            }

            UserAccount account = new UserAccount();
            account.userNum = rs.getInt("user_num");
            account.passwordHash = rs.getString("passwd");
            account.nickname = rs.getString("nickname");
            account.profileImage = rs.getString("profile_image");
            account.role = rs.getInt("role");
            account.status = rs.getInt("status");

            return account;

        } finally {
            close(rs);
            close(pstmt);
        }
    }

    private Membership getActiveMembershipForUpdate(Connection conn, int userNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                    "SELECT cm.clubs_num, " +
                    "       cm.role AS club_role, " +
                    "       c.name AS club_name, " +
                    "       c.user_num AS leader_user_num " +
                    "  FROM clubs_member cm " +
                    "  JOIN clubs c ON c.club_num = cm.clubs_num " +
                    " WHERE cm.user_num = ? " +
                    "   AND cm.status = ? " +
                    "   AND c.status <> 3 " +
                    " FOR UPDATE OF cm.status";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            pstmt.setInt(2, CLUB_MEMBER_ACTIVE);

            rs = pstmt.executeQuery();

            if (!rs.next()) {
                return null;
            }

            Membership membership = new Membership();
            membership.clubNum = rs.getInt("clubs_num");
            membership.clubRole = rs.getInt("club_role");
            membership.clubName = rs.getString("club_name");
            membership.leaderUserNum = rs.getInt("leader_user_num");

            return membership;

        } finally {
            close(rs);
            close(pstmt);
        }
    }

    private int countActiveAttendance(Connection conn, int userNum, int clubNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                    "SELECT COUNT(*) " +
                    "  FROM match_attendance ma " +
                    "  JOIN matches m ON m.match_num = ma.match_num " +
                    "  LEFT JOIN stadium_reservations sr ON sr.res_num = m.res_num " +
                    " WHERE ma.user_num = ? " +
                    "   AND ma.club_num = ? " +
                    "   AND ma.status = ? " +
                    "   AND m.status IN (?, ?) " +
                    "   AND (sr.res_date IS NULL OR sr.res_date >= TRUNC(SYSDATE))";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            pstmt.setInt(2, clubNum);
            pstmt.setInt(3, ATTENDANCE_CONFIRMED);
            pstmt.setInt(4, MATCH_STATUS_RECRUITING);
            pstmt.setInt(5, MATCH_STATUS_CONFIRMED);

            rs = pstmt.executeQuery();

            return rs.next() ? rs.getInt(1) : 0;

        } finally {
            close(rs);
            close(pstmt);
        }
    }

    private void cancelActiveAttendance(Connection conn, int userNum, int clubNum) throws Exception {
        PreparedStatement pstmt = null;

        try {
            String sql =
                    "UPDATE match_attendance ma " +
                    "   SET status = ? " +
                    " WHERE ma.user_num = ? " +
                    "   AND ma.club_num = ? " +
                    "   AND ma.status = ? " +
                    "   AND EXISTS ( " +
                    "       SELECT 1 " +
                    "         FROM matches m " +
                    "         LEFT JOIN stadium_reservations sr ON sr.res_num = m.res_num " +
                    "        WHERE m.match_num = ma.match_num " +
                    "          AND m.status IN (?, ?) " +
                    "          AND (sr.res_date IS NULL OR sr.res_date >= TRUNC(SYSDATE)) " +
                    "   )";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, ATTENDANCE_CANCELED);
            pstmt.setInt(2, userNum);
            pstmt.setInt(3, clubNum);
            pstmt.setInt(4, ATTENDANCE_CONFIRMED);
            pstmt.setInt(5, MATCH_STATUS_RECRUITING);
            pstmt.setInt(6, MATCH_STATUS_CONFIRMED);

            pstmt.executeUpdate();

        } finally {
            close(pstmt);
        }
    }

    private void leaveClub(Connection conn, int userNum, int clubNum) throws Exception {
        PreparedStatement pstmt = null;

        try {
            String sql =
                    "UPDATE clubs_member " +
                    "   SET status = ? " +
                    " WHERE clubs_num = ? " +
                    "   AND user_num = ? " +
                    "   AND status = ? " +
                    "   AND role = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, CLUB_MEMBER_LEFT);
            pstmt.setInt(2, clubNum);
            pstmt.setInt(3, userNum);
            pstmt.setInt(4, CLUB_MEMBER_ACTIVE);
            pstmt.setInt(5, CLUB_ROLE_MEMBER);

            int updated = pstmt.executeUpdate();

            if (updated == 0) {
                throw new IllegalStateException("CLUB_LEAVE_FAILED");
            }

        } finally {
            close(pstmt);
        }
    }

    private void notifyLeader(Connection conn, Membership membership, String nickname) throws Exception {
        if (membership == null || membership.leaderUserNum <= 0) {
            return;
        }

        PreparedStatement pstmt = null;

        try {
            String sql =
                    "INSERT INTO notification ( " +
                    "    notification_num, user_num, title, content, notification_type, is_read, created_at " +
                    ") VALUES ( " +
                    "    notification_seq.NEXTVAL, ?, ?, ?, ?, 0, SYSDATE " +
                    ")";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, membership.leaderUserNum);
            pstmt.setString(2, "회원 탈퇴 알림");
            pstmt.setString(3, nickname + "님이 회원 탈퇴로 " + membership.clubName + "에서 자동 탈퇴되었습니다.");
            pstmt.setInt(4, 1);

            pstmt.executeUpdate();

        } finally {
            close(pstmt);
        }
    }

    private void cancelPendingClubJoinRequests(Connection conn, int userNum) throws Exception {
        PreparedStatement pstmt = null;

        try {
            String sql =
                    "UPDATE club_join_requests " +
                    "   SET status = 4, " +
                    "       processed_at = SYSDATE " +
                    " WHERE user_num = ? " +
                    "   AND status = 1";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);

            pstmt.executeUpdate();

        } finally {
            close(pstmt);
        }
    }

    private String createUniqueDeletedNickname(Connection conn, int userNum) throws Exception {
        for (int i = 0; i < 30; i++) {
            String nickname = "탈퇴회원_" + String.format("%04d", RANDOM.nextInt(10000));

            if (!existsNickname(conn, nickname)) {
                return nickname;
            }
        }

        String fallback = "탈퇴회원_" + String.format("%04d", Math.abs(userNum) % 10000);

        if (!existsNickname(conn, fallback)) {
            return fallback;
        }

        for (int i = 0; i < 100; i++) {
            String nickname = "탈퇴회원_" + String.format("%04d", (Math.abs(userNum) + i) % 10000);

            if (!existsNickname(conn, nickname)) {
                return nickname;
            }
        }

        return "탈퇴회원_" + Math.abs(UUID.randomUUID().hashCode());
    }

    private boolean existsNickname(Connection conn, String nickname) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql = "SELECT 1 FROM users WHERE nickname = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, nickname);

            rs = pstmt.executeQuery();

            return rs.next();

        } finally {
            close(rs);
            close(pstmt);
        }
    }

    private boolean checkPassword(String rawPassword, String passwordHash) {
        if (rawPassword == null || rawPassword.trim().length() == 0) {
            return false;
        }

        if (passwordHash == null || passwordHash.length() == 0) {
            return false;
        }

        try {
            return BCrypt.checkpw(rawPassword, passwordHash);
        } catch (Exception e) {
            return false;
        }
    }

    private void close(AutoCloseable ac) {
        if (ac != null) {
            try {
                ac.close();
            } catch (Exception ignored) {}
        }
    }

    private static class UserAccount {
        int userNum;
        String passwordHash;
        String nickname;
        String profileImage;
        int role;
        int status;
    }

    private static class Membership {
        int clubNum;
        int clubRole;
        int leaderUserNum;
        String clubName;
    }
}