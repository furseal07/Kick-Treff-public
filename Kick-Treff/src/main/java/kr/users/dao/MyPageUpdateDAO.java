package kr.users.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.users.vo.MyPageUpdateVO;
import kr.util.DBUtil;

/**
 * 마이페이지 프로필 수정 DAO
 */
public class MyPageUpdateDAO {

    private static MyPageUpdateDAO instance = new MyPageUpdateDAO();

    public static MyPageUpdateDAO getInstance() {
        return instance;
    }

    private MyPageUpdateDAO() {}

    /**
     * 수정 화면에 출력할 현재 프로필 정보 조회.
     */
    public MyPageUpdateVO getProfileForUpdate(int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        MyPageUpdateVO vo = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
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
                "       u.tier_score, " +
                "       u.created_at, " +
                "       up.position AS main_position " +
                "  FROM USERS u " +
                "  LEFT JOIN User_Position up " +
                "    ON up.user_num = u.user_num " +
                "   AND up.is_primary = 1 " +
                " WHERE u.user_num = ? " +
                "   AND u.status = 1";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                vo = new MyPageUpdateVO();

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
                vo.setTierScore(rs.getInt("tier_score"));
                vo.setTierLabel(tierScoreToLabel(rs.getInt("tier_score")));
                vo.setCreatedAt(rs.getDate("created_at"));

                int mainPosition = rs.getInt("main_position");

                if (!rs.wasNull()) {
                    vo.setMainPosition(mainPosition);
                    vo.setMainPositionLabel(positionToLabel(mainPosition));
                } else {
                    vo.setMainPosition(0);
                    vo.setMainPositionLabel("미설정");
                }
            }
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        if (vo != null) {
            int[] subPositions = getSubPositions(userNum);
            vo.setSubPositions(subPositions);
            vo.setSubPositionText(subPositionsToText(subPositions));
        }

        return vo;
    }

    /**
     * 닉네임 중복 검사. 현재 로그인 사용자 본인의 닉네임은 중복으로 보지 않는다.
     */
    public boolean isNicknameDuplicated(String nickname, int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT COUNT(*) " +
                "  FROM USERS " +
                " WHERE nickname = ? " +
                "   AND user_num <> ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, nickname);
            pstmt.setInt(2, userNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt(1) > 0;
            }

            return false;
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 이메일 중복 검사. 현재 로그인 사용자 본인의 이메일은 중복으로 보지 않는다.
     */
    public boolean isEmailDuplicated(String email, int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT COUNT(*) " +
                "  FROM USERS " +
                " WHERE email = ? " +
                "   AND user_num <> ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, email);
            pstmt.setInt(2, userNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt(1) > 0;
            }

            return false;
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 프로필 수정.
     * 수정 가능: 닉네임, 이메일, 전화번호, 주소, 프로필 이미지 경로, 주/부 포지션.
     * 수정 불가: 아이디, 이름, 가입일, 티어 점수.
     */
    public void updateProfile(MyPageUpdateVO vo) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            if (isNicknameDuplicated(conn, vo.getNickname(), vo.getUserNum())) {
                throw new IllegalStateException("DUPLICATED_NICKNAME");
            }

            if (isEmailDuplicated(conn, vo.getEmail(), vo.getUserNum())) {
                throw new IllegalStateException("DUPLICATED_EMAIL");
            }

            String sql =
                "UPDATE USERS " +
                "   SET nickname = ?, " +
                "       email = ?, " +
                "       phone = ?, " +
                "       zipcode = ?, " +
                "       address_basic = ?, " +
                "       address_detail = ?, " +
                "       profile_image = ?, " +
                "       updated_at = SYSDATE " +
                " WHERE user_num = ? " +
                "   AND status = 1";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, vo.getNickname());
            pstmt.setString(2, vo.getEmail());
            pstmt.setString(3, vo.getPhone());
            pstmt.setString(4, vo.getZipcode());
            pstmt.setString(5, vo.getAddressBasic());
            pstmt.setString(6, vo.getAddressDetail());
            pstmt.setString(7, emptyToNull(vo.getProfileImage()));
            pstmt.setInt(8, vo.getUserNum());

            int updated = pstmt.executeUpdate();

            if (updated == 0) {
                throw new IllegalStateException("USER_NOT_FOUND");
            }

            close(pstmt);
            pstmt = null;

            // 기존 포지션 전체 삭제 후 다시 등록
            sql = "DELETE FROM User_Position WHERE user_num = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, vo.getUserNum());
            pstmt.executeUpdate();

            close(pstmt);
            pstmt = null;

            // 주 포지션 등록
            sql =
                "INSERT INTO User_Position " +
                "       (position_num, user_num, position, is_primary, created_at) " +
                "VALUES (user_position_seq.NEXTVAL, ?, ?, 1, SYSDATE)";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, vo.getUserNum());
            pstmt.setInt(2, vo.getMainPosition());
            pstmt.executeUpdate();

            close(pstmt);
            pstmt = null;

            // 부 포지션 등록
            int[] subPositions = vo.getSubPositions();

            if (subPositions != null && subPositions.length > 0) {
                sql =
                    "INSERT INTO User_Position " +
                    "       (position_num, user_num, position, is_primary, created_at) " +
                    "VALUES (user_position_seq.NEXTVAL, ?, ?, 2, SYSDATE)";

                pstmt = conn.prepareStatement(sql);

                for (int sub : subPositions) {
                    if (sub <= 0 || sub > 4) {
                        continue;
                    }

                    if (sub == vo.getMainPosition()) {
                        continue;
                    }

                    pstmt.setInt(1, vo.getUserNum());
                    pstmt.setInt(2, sub);
                    pstmt.executeUpdate();
                }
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

    private int[] getSubPositions(int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Integer> list = new ArrayList<Integer>();

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT position " +
                "  FROM User_Position " +
                " WHERE user_num = ? " +
                "   AND is_primary <> 1 " +
                " ORDER BY position";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                list.add(Integer.valueOf(rs.getInt("position")));
            }
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        int[] result = new int[list.size()];

        for (int i = 0; i < list.size(); i++) {
            result[i] = list.get(i).intValue();
        }

        return result;
    }

    private boolean isNicknameDuplicated(Connection conn, String nickname, int userNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT COUNT(*) " +
                "  FROM USERS " +
                " WHERE nickname = ? " +
                "   AND user_num <> ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, nickname);
            pstmt.setInt(2, userNum);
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

    private boolean isEmailDuplicated(Connection conn, String email, int userNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT COUNT(*) " +
                "  FROM USERS " +
                " WHERE email = ? " +
                "   AND user_num <> ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, email);
            pstmt.setInt(2, userNum);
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

    private String subPositionsToText(int[] positions) {
        if (positions == null || positions.length == 0) {
            return "미설정";
        }

        StringBuilder sb = new StringBuilder();

        for (int i = 0; i < positions.length; i++) {
            if (i > 0) {
                sb.append(", ");
            }

            sb.append(positionToLabel(positions[i]));
        }

        return sb.toString();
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

    private String emptyToNull(String value) {
        if (value == null || value.trim().length() == 0) {
            return null;
        }

        return value.trim();
    }

    private void close(AutoCloseable ac) {
        if (ac != null) {
            try {
                ac.close();
            } catch (Exception ignored) {}
        }
    }
}
