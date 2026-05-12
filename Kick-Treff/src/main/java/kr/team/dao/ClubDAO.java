package kr.team.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import kr.team.vo.ClubMemberBriefVO;
import kr.team.vo.ClubMembersVO;
import kr.team.vo.ClubSearchVO;
import kr.team.vo.ClubVO;
import kr.util.DBUtil;

public class ClubDAO {

    private static ClubDAO instance = new ClubDAO();

    public static ClubDAO getInstance() {
        return instance;
    }

    private ClubDAO() {}

    /* =========================================================
       클럽 생성 / 중복체크
       ========================================================= */

    /**
     * 현재 사용자가 정상 소속 클럽을 가지고 있는지 확인.
     *
     * clubs_member.status
     * 1 = 정상
     *
     * clubs.status
     * 1 = 모집중
     * 2 = 모집마감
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

    /**
     * 클럽명 중복 확인.
     */
    public boolean isClubNameDuplicated(String name) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT COUNT(*) " +
                "  FROM clubs " +
                " WHERE name = ?";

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
     * 1. 이미 소속팀이 있는지 확인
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

            if (getMyActiveClubNum(conn, club.getUserNum()) > 0) {
                throw new IllegalStateException("ALREADY_HAS_CLUB");
            }

            if (isClubNameDuplicated(conn, club.getName())) {
                throw new IllegalStateException("DUPLICATED_CLUB_NAME");
            }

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
            pstmt.setInt(8, club.getStatus());

            pstmt.executeUpdate();

            close(pstmt);
            pstmt = null;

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

    private boolean isClubNameDuplicated(Connection conn, String name) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT COUNT(*) " +
                "  FROM clubs " +
                " WHERE name = ?";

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

    /* =========================================================
       팀 찾기 목록 / 검색 / 필터 / 페이징
       ========================================================= */

    public int getClubCount(ClubSearchVO search) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            ArrayList<Object> params = new ArrayList<Object>();

            StringBuilder sql = new StringBuilder();
            sql.append("SELECT COUNT(*) ");
            sql.append("  FROM clubs c ");
            sql.append(" WHERE c.status <> 3 ");

            appendSearchCondition(sql, params, search);

            pstmt = conn.prepareStatement(sql.toString());
            setParams(pstmt, params);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt(1);
            }

            return 0;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    public List<ClubVO> getClubList(ClubSearchVO search, int startRow, int endRow) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        List<ClubVO> list = new ArrayList<ClubVO>();

        try {
            conn = DBUtil.getConnection();

            ArrayList<Object> params = new ArrayList<Object>();

            StringBuilder inner = new StringBuilder();
            inner.append("SELECT c.club_num, ");
            inner.append("       c.user_num, ");
            inner.append("       c.name, ");
            inner.append("       c.region, ");
            inner.append("       c.tier_score, ");
            inner.append("       c.descri, ");
            inner.append("       c.max_number, ");
            inner.append("       c.created_at, ");
            inner.append("       c.photo, ");
            inner.append("       c.status, ");
            inner.append("       c.updated_at, ");
            inner.append("       u.nickname AS leader_nickname, ");
            inner.append("       (SELECT COUNT(*) ");
            inner.append("          FROM clubs_member cm ");
            inner.append("         WHERE cm.clubs_num = c.club_num ");
            inner.append("           AND cm.status = 1) AS member_count ");
            inner.append("  FROM clubs c ");
            inner.append("  JOIN USERS u ON u.user_num = c.user_num ");
            inner.append(" WHERE c.status <> 3 ");

            appendSearchCondition(inner, params, search);

            inner.append(getOrderBy(search == null ? null : search.getSort()));

            String sql =
                "SELECT * FROM ( " +
                "  SELECT a.*, ROWNUM rnum " +
                "    FROM ( " + inner.toString() + " ) a " +
                "   WHERE ROWNUM <= ? " +
                ") WHERE rnum >= ?";

            params.add(endRow);
            params.add(startRow);

            pstmt = conn.prepareStatement(sql);
            setParams(pstmt, params);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                ClubVO club = new ClubVO();

                club.setClubNum(rs.getInt("club_num"));
                club.setUserNum(rs.getInt("user_num"));
                club.setName(rs.getString("name"));
                club.setRegion(rs.getString("region"));
                club.setTierScore(rs.getInt("tier_score"));
                club.setDescri(rs.getString("descri"));
                club.setMaxNumber(rs.getInt("max_number"));
                club.setCreatedAt(rs.getDate("created_at"));
                club.setPhoto(rs.getString("photo"));
                club.setStatus(rs.getInt("status"));
                club.setUpdatedAt(rs.getDate("updated_at"));
                club.setLeaderNickname(rs.getString("leader_nickname"));
                club.setMemberCount(rs.getInt("member_count"));

                Map<String, Integer> stat = getClubStat(conn, club.getClubNum());
                club.setWin(stat.get("win"));
                club.setDraw(stat.get("draw"));
                club.setLoss(stat.get("loss"));

                club.setMemberList(getMemberBriefList(conn, club.getClubNum(), 5));

                list.add(club);
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return list;
    }

    private void appendSearchCondition(StringBuilder sql, ArrayList<Object> params, ClubSearchVO search) {
        if (search == null) {
            return;
        }

        int status = parseInt(search.getStatus(), 0);

        if (status == 1 || status == 2) {
            sql.append(" AND c.status = ? ");
            params.add(status);
        }

        if (hasText(search.getKeyword())) {
            sql.append(" AND LOWER(c.name) LIKE LOWER(?) ");
            params.add("%" + search.getKeyword().trim() + "%");
        }

        /*
         * DB region 예시:
         * 서울 중구, 서울 강남구, 경기 성남시
         *
         * JSP sido 값:
         * 서울특별시, 경기도, 인천광역시
         *
         * 그래서 시/도 값은 DB에 맞는 짧은 키워드로 변환해서 검색한다.
         */
        if (hasText(search.getSido())) {
            String sidoKeyword = normalizeSido(search.getSido());

            if (hasText(sidoKeyword)) {
                sql.append(" AND c.region LIKE ? ");
                params.add("%" + sidoKeyword + "%");
            }
        }

        /*
         * sigunguList는 현재 clubs.region 전체 값을 내려준다.
         * 예: 서울 중구, 서울 강남구
         * 따라서 선택한 값이 있으면 정확히 해당 region으로 필터링한다.
         */
        if (hasText(search.getSigungu())) {
            sql.append(" AND c.region = ? ");
            params.add(search.getSigungu().trim());
        }

        /*
         * 팀 티어 기준은 teamList.jsp의 뱃지 표시 기준과 동일하게 맞춘다.
         *
         * 1 = Bronze   : 0 ~ 299
         * 2 = Silver   : 300 ~ 599
         * 3 = Gold     : 600 ~ 999
         * 4 = Platinum : 1000 ~ 1499
         * 5 = Diamond  : 1500 이상
         */
        int tier = parseInt(search.getTier(), 0);

        if (tier == 1) {
            sql.append(" AND c.tier_score < 300 ");
        } else if (tier == 2) {
            sql.append(" AND c.tier_score >= 300 AND c.tier_score < 600 ");
        } else if (tier == 3) {
            sql.append(" AND c.tier_score >= 600 AND c.tier_score < 1000 ");
        } else if (tier == 4) {
            sql.append(" AND c.tier_score >= 1000 AND c.tier_score < 1500 ");
        } else if (tier == 5) {
            sql.append(" AND c.tier_score >= 1500 ");
        }
    }

    private String getOrderBy(String sort) {
        if ("member".equals(sort)) {
            return " ORDER BY member_count DESC, c.created_at DESC, c.club_num DESC ";
        }

        if ("name".equals(sort)) {
            return " ORDER BY c.name ASC, c.club_num DESC ";
        }

        return " ORDER BY c.created_at DESC, c.club_num DESC ";
    }

    private void setParams(PreparedStatement pstmt, ArrayList<Object> params) throws Exception {
        for (int i = 0; i < params.size(); i++) {
            Object value = params.get(i);

            if (value instanceof Integer) {
                pstmt.setInt(i + 1, ((Integer) value).intValue());
            } else {
                pstmt.setString(i + 1, String.valueOf(value));
            }
        }
    }

    /* =========================================================
       내 클럽 / 상태 카운트 / 지역 목록
       ========================================================= */

    public int getClubStatusCount(int status) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT COUNT(*) " +
                "  FROM clubs " +
                " WHERE status = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, status);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt(1);
            }

            return 0;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    public ClubVO getMyClub(int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT c.club_num, " +
                "       c.user_num, " +
                "       c.name, " +
                "       c.region, " +
                "       c.tier_score, " +
                "       c.descri, " +
                "       c.max_number, " +
                "       c.created_at, " +
                "       c.photo, " +
                "       c.status, " +
                "       c.updated_at, " +
                "       cm.role AS member_role " +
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
                ClubVO club = new ClubVO();

                club.setClubNum(rs.getInt("club_num"));
                club.setUserNum(rs.getInt("user_num"));
                club.setName(rs.getString("name"));
                club.setRegion(rs.getString("region"));
                club.setTierScore(rs.getInt("tier_score"));
                club.setDescri(rs.getString("descri"));
                club.setMaxNumber(rs.getInt("max_number"));
                club.setCreatedAt(rs.getDate("created_at"));
                club.setPhoto(rs.getString("photo"));
                club.setStatus(rs.getInt("status"));
                club.setUpdatedAt(rs.getDate("updated_at"));

                int memberRole = rs.getInt("member_role");
                club.setLeaderNickname(memberRole == 2 ? "CAPTAIN" : "MEMBER");

                club.setMemberCount(getClubMemberCount(conn, club.getClubNum()));

                Map<String, Integer> stat = getClubStat(conn, club.getClubNum());
                club.setWin(stat.get("win"));
                club.setDraw(stat.get("draw"));
                club.setLoss(stat.get("loss"));

                club.setMemberList(getMemberBriefList(conn, club.getClubNum(), 5));

                return club;
            }

            return null;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    public int getClubMemberCount(int clubNum) throws Exception {
        Connection conn = null;

        try {
            conn = DBUtil.getConnection();
            return getClubMemberCount(conn, clubNum);
        } finally {
            DBUtil.executeClose(null, null, conn);
        }
    }

    private int getClubMemberCount(Connection conn, int clubNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String sql =
                "SELECT COUNT(*) " +
                "  FROM clubs_member " +
                " WHERE clubs_num = ? " +
                "   AND status = 1";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, clubNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt(1);
            }

            return 0;

        } finally {
            close(rs);
            close(pstmt);
        }
    }

    public List<String> getSigunguList(String sido) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        List<String> list = new ArrayList<String>();

        try {
            conn = DBUtil.getConnection();

            String sql;

            if (hasText(sido)) {
                String sidoKeyword = normalizeSido(sido);

                sql =
                    "SELECT DISTINCT region " +
                    "  FROM clubs " +
                    " WHERE status <> 3 " +
                    "   AND region LIKE ? " +
                    " ORDER BY region";

                pstmt = conn.prepareStatement(sql);
                pstmt.setString(1, "%" + sidoKeyword + "%");
            } else {
                sql =
                    "SELECT DISTINCT region " +
                    "  FROM clubs " +
                    " WHERE status <> 3 " +
                    " ORDER BY region";

                pstmt = conn.prepareStatement(sql);
            }

            rs = pstmt.executeQuery();

            while (rs.next()) {
                list.add(rs.getString("region"));
            }

            return list;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /* =========================================================
       클럽 상세 / 전적 / 멤버
       ========================================================= */

    public ClubVO getClub(int clubNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT c.club_num, " +
                "       c.user_num, " +
                "       c.name, " +
                "       c.region, " +
                "       c.tier_score, " +
                "       c.descri, " +
                "       c.max_number, " +
                "       c.created_at, " +
                "       c.photo, " +
                "       c.status, " +
                "       c.updated_at, " +
                "       u.nickname AS leader_nickname " +
                "  FROM clubs c " +
                "  JOIN USERS u ON u.user_num = c.user_num " +
                " WHERE c.club_num = ? " +
                "   AND c.status <> 3";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, clubNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                ClubVO club = new ClubVO();

                club.setClubNum(rs.getInt("club_num"));
                club.setUserNum(rs.getInt("user_num"));
                club.setName(rs.getString("name"));
                club.setRegion(rs.getString("region"));
                club.setTierScore(rs.getInt("tier_score"));
                club.setDescri(rs.getString("descri"));
                club.setMaxNumber(rs.getInt("max_number"));
                club.setCreatedAt(rs.getDate("created_at"));
                club.setPhoto(rs.getString("photo"));
                club.setStatus(rs.getInt("status"));
                club.setUpdatedAt(rs.getDate("updated_at"));
                club.setLeaderNickname(rs.getString("leader_nickname"));

                club.setMemberCount(getClubMemberCount(conn, clubNum));

                Map<String, Integer> stat = getClubStat(conn, clubNum);
                club.setWin(stat.get("win"));
                club.setDraw(stat.get("draw"));
                club.setLoss(stat.get("loss"));

                club.setMemberList(getMemberBriefList(conn, clubNum, 5));

                return club;
            }

            return null;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    public Map<String, Integer> getClubStat(int clubNum) throws Exception {
        Connection conn = null;

        try {
            conn = DBUtil.getConnection();
            return getClubStat(conn, clubNum);
        } finally {
            DBUtil.executeClose(null, null, conn);
        }
    }

    private Map<String, Integer> getClubStat(Connection conn, int clubNum) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        Map<String, Integer> map = new HashMap<String, Integer>();
        map.put("win", 0);
        map.put("draw", 0);
        map.put("loss", 0);
        map.put("rate", 0);

        try {
            String sql =
                "SELECT COUNT(*) AS played, " +
                "       NVL(SUM(CASE WHEN mr.home_score = mr.away_score THEN 1 ELSE 0 END), 0) AS draw_count, " +
                "       NVL(SUM(CASE WHEN mr.win_club = ? THEN 1 ELSE 0 END), 0) AS win_count, " +
                "       NVL(SUM(CASE WHEN mr.home_score <> mr.away_score " +
                "                 AND (mr.win_club IS NULL OR mr.win_club <> ?) THEN 1 ELSE 0 END), 0) AS loss_count " +
                "  FROM matches m " +
                "  JOIN match_results mr ON mr.match_num = m.match_num " +
                " WHERE m.status = 3 " +
                "   AND (m.home_num = ? OR m.away_num = ?)";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, clubNum);
            pstmt.setInt(3, clubNum);
            pstmt.setInt(4, clubNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                int played = rs.getInt("played");
                int win = rs.getInt("win_count");
                int draw = rs.getInt("draw_count");
                int loss = rs.getInt("loss_count");

                map.put("win", win);
                map.put("draw", draw);
                map.put("loss", loss);

                if (played > 0) {
                    map.put("rate", (int) Math.round(win * 100.0 / played));
                }
            }

            return map;

        } finally {
            close(rs);
            close(pstmt);
        }
    }

    private List<ClubMemberBriefVO> getMemberBriefList(Connection conn, int clubNum, int limit) throws Exception {
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        List<ClubMemberBriefVO> list = new ArrayList<ClubMemberBriefVO>();

        try {
            String sql =
                "SELECT * FROM ( " +
                "  SELECT u.user_num, " +
                "         u.nickname, " +
                "         u.profile_image, " +
                "         cm.role " +
                "    FROM clubs_member cm " +
                "    JOIN USERS u ON u.user_num = cm.user_num " +
                "   WHERE cm.clubs_num = ? " +
                "     AND cm.status = 1 " +
                "   ORDER BY CASE WHEN cm.role = 2 THEN 0 ELSE 1 END, cm.created_at ASC " +
                ") WHERE ROWNUM <= ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, limit);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                ClubMemberBriefVO member = new ClubMemberBriefVO();

                member.setUserNum(rs.getInt("user_num"));
                member.setNickname(rs.getString("nickname"));
                member.setProfileImage(rs.getString("profile_image"));
                member.setRole(rs.getInt("role"));

                list.add(member);
            }

            return list;

        } finally {
            close(rs);
            close(pstmt);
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
    		
    		sql = "select * from clubs_member where user_num = ?";
    		
    		pstmt = conn.prepareStatement(sql);
    		pstmt.setLong(1, user_num);
    		rs = pstmt.executeQuery();
    		clubMember = new ClubMembersVO();
    		if(rs.next()) {
    			clubMember.setClub_num(rs.getLong("clubs_num"));
    			clubMember.setRole(rs.getInt("role"));
    		}
    		
    	}catch(Exception e) {
    		throw new Exception(e);
    	}finally {
    		DBUtil.executeClose(rs, pstmt, conn);
    	}
    	return clubMember;
    }
    
    // 팀 정보 수정
    public void updateClub(ClubVO club) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
 
        try {
            conn = DBUtil.getConnection();
 
            String sql =
                "UPDATE clubs " +
                "   SET region      = ?, " +
                "       descri      = ?, " +
                "       max_number  = ?, " +
                "       photo       = ?, " +
                "       status      = ?, " +
                "       updated_at  = SYSDATE " +
                " WHERE club_num    = ? " +
                "   AND user_num    = ? " +
                "   AND status     <> 3";  // 해체된 클럽은 수정 불가
 
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, club.getRegion());
            pstmt.setString(2, club.getDescri());
            pstmt.setInt   (3, club.getMaxNumber());
            pstmt.setString(4, club.getPhoto());       // null 허용 (로고 삭제)
            pstmt.setInt   (5, club.getStatus());
            pstmt.setInt   (6, club.getClubNum());
            pstmt.setInt   (7, club.getUserNum());
 
            int updateCount = pstmt.executeUpdate();
 
            if (updateCount == 0) {
                // 팀장 불일치이거나 이미 해체된 클럽
                throw new IllegalStateException("NOT_AUTHORIZED");
            }
 
        } finally {
            DBUtil.executeClose(null, pstmt, conn);
        }
    }
   
    
    public int getMyClubRole(int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT cm.role " +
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
                return rs.getInt("role");
            }

            return 0;
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /* =========================================================
       공통 유틸
       ========================================================= */

    private boolean hasText(String value) {
        return value != null && value.trim().length() > 0;
    }

    private int parseInt(String value, int defaultValue) {
        try {
            if (value == null || value.trim().length() == 0) {
                return defaultValue;
            }

            return Integer.parseInt(value.trim());

        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }

    private void close(AutoCloseable ac) {
        if (ac != null) {
            try {
                ac.close();
            } catch (Exception ignored) {}
        }
    }
    
    private String normalizeSido(String sido) {
        if (sido == null) {
            return "";
        }

        sido = sido.trim();

        if ("서울특별시".equals(sido)) {
            return "서울";
        }

        if ("경기도".equals(sido)) {
            return "경기";
        }

        if ("인천광역시".equals(sido)) {
            return "인천";
        }

        if ("부산광역시".equals(sido)) {
            return "부산";
        }

        if ("대구광역시".equals(sido)) {
            return "대구";
        }

        if ("광주광역시".equals(sido)) {
            return "광주";
        }

        if ("대전광역시".equals(sido)) {
            return "대전";
        }

        if ("울산광역시".equals(sido)) {
            return "울산";
        }

        if ("세종특별자치시".equals(sido)) {
            return "세종";
        }

        if ("강원도".equals(sido)) {
            return "강원";
        }

        if ("충청북도".equals(sido)) {
            return "충북";
        }

        if ("충청남도".equals(sido)) {
            return "충남";
        }

        if ("전라북도".equals(sido)) {
            return "전북";
        }

        if ("전라남도".equals(sido)) {
            return "전남";
        }

        if ("경상북도".equals(sido)) {
            return "경북";
        }

        if ("경상남도".equals(sido)) {
            return "경남";
        }

        if ("제주특별자치도".equals(sido)) {
            return "제주";
        }

        return sido;
    }
}