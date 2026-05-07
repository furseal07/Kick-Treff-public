package kr.team.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.List;

import kr.team.vo.ClubMembersVO;
import kr.team.vo.ClubVO;
import kr.util.DBUtil;

public class ClubDAO {

    private static ClubDAO instance = new ClubDAO();

    public static ClubDAO getInstance() {
        return instance;
    }

    private ClubDAO() {}
    
    /**
     * 현재 사용자가 정상 소속 클럽을 가지고 있는지 확인.
     *
     * clubs_member.status
     * 1 = 정상
     *
     * clubs.status
     * 3 = 해체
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
    
    /*
     * 내 클럽 번호/역할 가져오기
     */
    public ClubMembersVO getMyClubNum(long user_num) throws Exception{
    	Connection conn = null;
    	PreparedStatement pstmt = null;
    	ResultSet rs = null;
    	ClubMembersVO clubMember = null;
    	String sql = null;
    	
    	try {
    		conn = DBUtil.getConnection();
    		
    		sql = "select * from club_members where user_num = ?";
    		
    		pstmt = conn.prepareStatement(sql);
    		pstmt.setLong(1, user_num);
    		rs = pstmt.executeQuery();
    		clubMember = new ClubMembersVO();
    		if(rs.next()) {
    			clubMember.setClub_num(rs.getLong("club_num"));
    			clubMember.setRole(rs.getInt("role"));
    		}
    		
    	}catch(Exception e) {
    		throw new Exception(e);
    	}finally {
    		DBUtil.executeClose(rs, pstmt, conn);
    	}
    	return clubMember;
    }
    

    /**
     * 클럽명 중복 확인.
     */
    public boolean isClubNameDuplicated(String name) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql = "SELECT COUNT(*) FROM clubs WHERE name = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, name);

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
     * 클럽 생성.
     *
     * 처리 순서:
     * 1. 생성자가 이미 소속 클럽이 있는지 확인
     * 2. 클럽명 중복 확인
     * 3. clubs_seq.nextval 조회
     * 4. clubs insert
     * 5. clubs_member insert
     *    - status = 1 정상
     *    - role = 2 팀장
     * 6. commit
     */
    public int insertClub(ClubVO club) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        int clubNum = 0;

        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            // 1. 1인 1팀 정책 재검증
            if (getMyActiveClubNum(conn, club.getUserNum()) > 0) {
                throw new IllegalStateException("ALREADY_HAS_CLUB");
            }

            // 2. 클럽명 중복 재검증
            if (isClubNameDuplicated(conn, club.getName())) {
                throw new IllegalStateException("DUPLICATED_CLUB_NAME");
            }

            // 3. 클럽 번호 생성
            String seqSql = "SELECT clubs_seq.NEXTVAL FROM dual";
            pstmt = conn.prepareStatement(seqSql);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                clubNum = rs.getInt(1);
            }

            close(rs);
            close(pstmt);
            rs = null;
            pstmt = null;

            // 4. clubs insert
            String insertClubSql =
                "INSERT INTO clubs ( " +
                "    club_num, user_num, name, region, tier_score, " +
                "    descri, max_number, photo, status " +
                ") VALUES ( " +
                "    ?, ?, ?, ?, 0, " +
                "    ?, ?, ?, ? " +
                ")";

            pstmt = conn.prepareStatement(insertClubSql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, club.getUserNum());
            pstmt.setString(3, club.getName());
            pstmt.setString(4, club.getRegion());
            pstmt.setString(5, club.getDescri());
            pstmt.setInt(6, club.getMaxNumber());
            pstmt.setString(7, club.getPhoto());
            pstmt.setInt(8, club.getStatus()); // 1=모집중, 2=모집마감

            pstmt.executeUpdate();

            close(pstmt);
            pstmt = null;

            // 5. 생성자를 팀장으로 clubs_member에 등록
            String insertMemberSql =
                "INSERT INTO clubs_member ( " +
                "    clubs_num, user_num, status, role " +
                ") VALUES ( " +
                "    ?, ?, 1, 2 " +
                ")";

            pstmt = conn.prepareStatement(insertMemberSql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, club.getUserNum());

            pstmt.executeUpdate();

            conn.commit();

            return clubNum;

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
     * 트랜잭션 내부용 소속 클럽 확인.
     */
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

    /**
     * 트랜잭션 내부용 클럽명 중복 확인.
     */
    private boolean isClubNameDuplicated(Connection conn, String name) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql = "SELECT COUNT(*) FROM clubs WHERE name = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, name);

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

    private void close(AutoCloseable ac) {
        if (ac != null) {
            try {
                ac.close();
            } catch (Exception ignored) {}
        }
    }
}