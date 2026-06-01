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
    
    /**
     * 로그인 세션용 — 사용자의 대표 클럽 번호 + 역할을 한 번에 조회.
     * 여러 클럽 소속 시 팀장(role=2) 클럽을 우선 선택한다.
     * @return int[]{ clubNum, role }  소속 클럽 없으면 {0, 0}
     */
    public int[] getMyClubBrief(int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            // ROWNUM은 정렬 전에 적용되므로 인라인 뷰로 ORDER BY 먼저 처리
            String sql =
                "SELECT clubs_num, role FROM ( " +
                "    SELECT cm.clubs_num, cm.role " +
                "      FROM clubs_member cm " +
                "      JOIN clubs c ON c.club_num = cm.clubs_num " +
                "     WHERE cm.user_num = ? " +
                "       AND cm.status = 1 " +
                "       AND c.status <> 3 " +
                "     ORDER BY cm.role DESC, cm.clubs_num DESC " +
                ") WHERE ROWNUM = 1";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return new int[]{ rs.getInt("clubs_num"), rs.getInt("role") };
            }

            return new int[]{ 0, 0 };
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
    		
    		sql = "select * from clubs_member where user_num = ? and status = 1";
    		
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
            	    "UPDATE clubs c " +
            	    "   SET region      = ?, " +
            	    "       descri      = ?, " +
            	    "       max_number  = ?, " +
            	    "       photo       = ?, " +
            	    "       status      = ?, " +
            	    "       updated_at  = SYSDATE " +
            	    " WHERE c.club_num  = ? " +
            	    "   AND c.status   <> 3 " +
            	    "   AND ( " +
            	    "         c.user_num = ? " +
            	    "         OR EXISTS ( " +
            	    "              SELECT 1 " +
            	    "                FROM clubs_member cm " +
            	    "               WHERE cm.clubs_num = c.club_num " +
            	    "                 AND cm.user_num = ? " +
            	    "                 AND cm.status = 1 " +
            	    "                 AND cm.role = 2 " +
            	    "         ) " +
            	    "       )";
 
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, club.getRegion());
            pstmt.setString(2, club.getDescri());
            pstmt.setInt   (3, club.getMaxNumber());
            pstmt.setString(4, club.getPhoto());
            pstmt.setInt   (5, club.getStatus());
            pstmt.setInt   (6, club.getClubNum());
            pstmt.setInt   (7, club.getUserNum());
            pstmt.setInt   (8, club.getUserNum());
 
            int updateCount = pstmt.executeUpdate();
 
            if (updateCount == 0) {
                // 팀장 불일치이거나 이미 해체된 클럽
                throw new IllegalStateException("NOT_AUTHORIZED");
            }
 
        } finally {
            DBUtil.executeClose(null, pstmt, conn);
        }
    }
    
    /**
     * LDR-TEAM-03.01  클럽 해체 처리 — 단일 트랜잭션
     *
     * 처리 순서
     *  1. clubs.status = 3 (DISBANDED)          — 이미 해체면 예외
     *  2. 팀원 목록 수집 (알림 대상)
     *  3. clubs_member.status = 2 (전원 탈퇴)
     *  4. 진행중·매칭완료 매치 취소
     *     → 취소된 매치의 상대팀 club_num 수집
     *  5. commit
     *  6. 알림 발송 (commit 후 별도 처리 — 실패해도 해체는 유지)
     *     a. 내 클럽 팀원 전원 : "클럽이 해체되었습니다"
     *     b. 취소 매치 상대팀 팀원 : "예정된 매치가 취소되었습니다"
     *
     * matches.status 값
     *  1 = RECRUITING (모집중)
     *  2 = MATCHED    (매칭완료, 진행예정)
     *  3 = COMPLETED  (종료)
     *  4 = CANCELED   (취소)
     *
     * @throws IllegalStateException "ALREADY_DISBANDED" — 이미 해체 상태
     */
    public void disbandClub(int clubNum, int leaderUserNum) throws Exception {
 
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
 
        // 알림 발송 대상 (트랜잭션 밖에서 사용)
        List<Integer> memberUserNums   = new ArrayList<Integer>();
        List<Integer> opponentClubNums = new ArrayList<Integer>();
 
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);
 
            // ── Step 1. clubs.status = 3 ───────────────────────────────
            String disbandSql =
                "UPDATE clubs " +
                "   SET status     = 3, " +
                "       updated_at = SYSDATE " +
                " WHERE club_num  = ? " +
                "   AND user_num  = ? " +  // 팀장 이중 확인
                "   AND status   <> 3";   // 이미 해체면 0 rows
 
            pstmt = conn.prepareStatement(disbandSql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, leaderUserNum);
            int updated = pstmt.executeUpdate();
            close(pstmt); pstmt = null;
 
            if (updated == 0) {
                conn.rollback();
                throw new IllegalStateException("ALREADY_DISBANDED");
            }
 
            // ── Step 2. 팀원 목록 수집 ─────────────────────────────────
            String memberSql =
                "SELECT user_num FROM clubs_member " +
                " WHERE clubs_num = ? AND status = 1";
 
            pstmt = conn.prepareStatement(memberSql);
            pstmt.setInt(1, clubNum);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                memberUserNums.add(rs.getInt("user_num"));
            }
            close(rs); close(pstmt); rs = null; pstmt = null;
 
            // ── Step 3. clubs_member 전원 탈퇴 ─────────────────────────
            String kickAllSql =
                "UPDATE clubs_member " +
                "   SET status = 2 " +
                " WHERE clubs_num = ? AND status = 1";
 
            pstmt = conn.prepareStatement(kickAllSql);
            pstmt.setInt(1, clubNum);
            pstmt.executeUpdate();
            close(pstmt); pstmt = null;
 
            // ── Step 4a. 취소할 매치의 상대팀 수집 ─────────────────────
            String opponentSql =
                "SELECT match_num, home_num, away_num " +
                "  FROM matches " +
                " WHERE status IN (1, 2) " +
                "   AND (home_num = ? OR away_num = ?)";
 
            pstmt = conn.prepareStatement(opponentSql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, clubNum);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                int home = rs.getInt("home_num");
                int away = rs.getInt("away_num");
                int opponent = (home == clubNum) ? away : home;
                if (opponent > 0) {
                    opponentClubNums.add(opponent);
                }
            }
            close(rs); close(pstmt); rs = null; pstmt = null;
 
            // ── Step 4b. 매치 취소 ────────────────────────────────────
            String cancelMatchSql =
                "UPDATE matches " +
                "   SET status = 4 " +
                " WHERE status IN (1, 2) " +
                "   AND (home_num = ? OR away_num = ?)";
 
            pstmt = conn.prepareStatement(cancelMatchSql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, clubNum);
            pstmt.executeUpdate();
            close(pstmt); pstmt = null;
 
            // ── Step 5. commit ─────────────────────────────────────────
            conn.commit();
 
        } catch (IllegalStateException e) {
            conn.rollback();
            throw e;
        } catch (Exception e) {
            conn.rollback();
            throw e;
        } finally {
            if (conn != null) {
                try { conn.setAutoCommit(true); } catch (Exception ignored) {}
            }
            DBUtil.executeClose(rs, pstmt, conn);
        }
 
        // ── Step 6. 알림 발송 (commit 후 별도 — 실패해도 해체는 유지) ──
        try {
            sendDisbandNotifications(clubNum, memberUserNums, opponentClubNums);
        } catch (Exception ignored) {
            // 알림 실패는 무시 (해체 자체는 이미 완료)
        }
    }
    
    /**
     * LDR-TEAM-04.01  팀장 권한 양도 — 단일 트랜잭션
     *
     * 처리 순서
     *  1. 대상자가 이미 팀장인지 체크 (동시성 방어)
     *  2. clubs.user_num = newLeaderUserNum
     *  3. 기존 팀장 clubs_member.role = 1 (MEMBER)
     *  4. 신규 팀장 clubs_member.role = 2 (LEADER)
     *  5. commit
     *  6. 알림 발송 (commit 후, 실패해도 양도는 유지)
     *
     * @param clubNum          클럽 번호
     * @param currentLeader    현재 팀장 user_num
     * @param newLeader        새 팀장 user_num
     * @throws IllegalStateException "ALREADY_LEADER" — 대상자가 이미 팀장
     */
    public void transferLeader(int clubNum, int currentLeader, int newLeader) throws Exception {
 
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
 
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);
 
            // ── Step 1. 대상자가 이미 팀장이면 중단 ───────────────────
            String checkSql =
                "SELECT role FROM clubs_member " +
                " WHERE clubs_num = ? AND user_num = ? AND status = 1";
 
            pstmt = conn.prepareStatement(checkSql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, newLeader);
            rs = pstmt.executeQuery();
 
            if (rs.next() && rs.getInt("role") == 2) {
                conn.rollback();
                throw new IllegalStateException("ALREADY_LEADER");
            }
            close(rs); close(pstmt); rs = null; pstmt = null;
 
            // ── Step 2. clubs.user_num 변경 ───────────────────────────
            String updateClubSql =
            	    "UPDATE clubs c " +
            	    "   SET user_num   = ?, " +
            	    "       updated_at = SYSDATE " +
            	    " WHERE c.club_num = ? " +
            	    "   AND c.status  <> 3 " +
            	    "   AND ( " +
            	    "         c.user_num = ? " +
            	    "         OR EXISTS ( " +
            	    "              SELECT 1 " +
            	    "                FROM clubs_member cm " +
            	    "               WHERE cm.clubs_num = c.club_num " +
            	    "                 AND cm.user_num = ? " +
            	    "                 AND cm.status = 1 " +
            	    "                 AND cm.role = 2 " +
            	    "         ) " +
            	    "       )";
 
            pstmt = conn.prepareStatement(updateClubSql);
            pstmt.setInt(1, newLeader);
            pstmt.setInt(2, clubNum);
            pstmt.setInt(3, currentLeader);
            pstmt.setInt(4, currentLeader);
            int updated = pstmt.executeUpdate();
            close(pstmt); pstmt = null;
 
            if (updated == 0) {
                conn.rollback();
                throw new IllegalStateException("CLUB_NOT_FOUND");
            }
 
            // ── Step 3. 기존 팀장 → MEMBER ────────────────────────────
            String demoteSql =
                "UPDATE clubs_member " +
                "   SET role = 1 " +
                " WHERE clubs_num = ? AND user_num = ? AND status = 1";
 
            pstmt = conn.prepareStatement(demoteSql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, currentLeader);
            pstmt.executeUpdate();
            close(pstmt); pstmt = null;
 
            // ── Step 4. 신규 팀장 → LEADER ────────────────────────────
            String promoteSql =
                "UPDATE clubs_member " +
                "   SET role = 2 " +
                " WHERE clubs_num = ? AND user_num = ? AND status = 1";
 
            pstmt = conn.prepareStatement(promoteSql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, newLeader);
            pstmt.executeUpdate();
            close(pstmt); pstmt = null;
 
            // ── Step 5. commit ────────────────────────────────────────
            conn.commit();
 
        } catch (IllegalStateException e) {
            rollback(conn); throw e;
        } catch (Exception e) {
            rollback(conn); throw e;
        } finally {
            if (conn != null) {
                try { conn.setAutoCommit(true); } catch (Exception ignored) {}
            }
            DBUtil.executeClose(rs, pstmt, conn);
        }
 
        // ── Step 6. 알림 발송 (commit 후 별도) ───────────────────────
        try {
            sendTransferNotifications(currentLeader, newLeader);
        } catch (Exception ignored) {
            // 알림 실패는 무시 — 양도 자체는 완료됨
        }
    }
 
    /**
     * 알림 발송 — 양도 완료 후 양 사용자에게
     *
     * notification_type
     *   3 = 팀 관련 알림 (기존 코드와 맞춰서 변경하세요)
     */
    private void sendTransferNotifications(int currentLeader, int newLeader) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
 
        try {
            conn = DBUtil.getConnection();
 
            String sql =
                "INSERT INTO notification " +
                "  (notification_num, user_num, title, content, notification_type, is_read, created_at) " +
                "VALUES (notification_seq.NEXTVAL, ?, ?, ?, 3, 0, SYSDATE)";
 
            pstmt = conn.prepareStatement(sql);
 
            // 신규 팀장 알림
            pstmt.setInt   (1, newLeader);
            pstmt.setString(2, "팀장 권한이 양도되었습니다");
            pstmt.setString(3, "팀장 권한이 귀하에게 이양되었습니다. 이제 팀을 관리할 수 있습니다.");
            pstmt.addBatch();
 
            // 기존 팀장 알림
            pstmt.setInt   (1, currentLeader);
            pstmt.setString(2, "팀장 권한을 양도했습니다");
            pstmt.setString(3, "팀장 권한 양도가 완료되었습니다. 일반 팀원으로 전환되었습니다.");
            pstmt.addBatch();
 
            pstmt.executeBatch();
 
        } finally {
            DBUtil.executeClose(null, pstmt, conn);
        }
    }
 
    /**
     * 권한 양도 폼용 팀원 목록 조회
     *
     * - 본인(현재 팀장) 제외
     * - 활성 팀원(status=1)만
     * - role=1 인 일반 팀원만 (role=2 팀장은 제외 — 본인뿐이므로 중복)
     * - 가입일 오름차순
     */
    public List<ClubMemberBriefVO> getMembersForTransfer(int clubNum, int currentLeaderUserNum)
            throws Exception {
 
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<ClubMemberBriefVO> list = new ArrayList<ClubMemberBriefVO>();
 
        try {
            conn = DBUtil.getConnection();
 
            String sql =
                "SELECT cm.user_num, " +
                "       u.nickname, " +
                "       u.profile_image, " +
                "       u.tier_score, " +
                "       cm.created_at " +
                "  FROM clubs_member cm " +
                "  JOIN users u ON u.user_num = cm.user_num " +
                " WHERE cm.clubs_num = ? " +
                "   AND cm.status   = 1 " +
                "   AND cm.role     = 1 " +   // 일반 팀원만
                "   AND cm.user_num <> ? " +  // 본인(팀장) 제외
                " ORDER BY cm.created_at ASC";
 
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, currentLeaderUserNum);
            rs = pstmt.executeQuery();
 
            while (rs.next()) {
                ClubMemberBriefVO m = new ClubMemberBriefVO();
                m.setUserNum     (rs.getInt   ("user_num"));
                m.setNickname    (rs.getString ("nickname"));
                m.setProfileImage(rs.getString ("profile_image"));
                m.setRole        (1);
                m.setTierScore   (rs.getInt   ("tier_score")); // ← VO 에 추가 필요 (아래 가이드 참조)
                list.add(m);
            }
 
            return list;
 
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }
 
    /**
     * 특정 사용자가 해당 클럽의 활성 팀원인지 확인
     * (ClubTransferAction 에서 대상 팀원 유효성 검증용)
     */
    public boolean isActiveMember(int clubNum, int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
 
        try {
            conn = DBUtil.getConnection();
 
            String sql =
                "SELECT COUNT(*) FROM clubs_member " +
                " WHERE clubs_num = ? AND user_num = ? AND status = 1";
 
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, userNum);
            rs = pstmt.executeQuery();
 
            return rs.next() && rs.getInt(1) > 0;
 
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }
 
    /**
     * 진행중 또는 매칭완료 상태의 매치 수 조회 (해체 전 경고 안내용)
     *
     * matches.status IN (1, 2) = RECRUITING + MATCHED
     */
    public int getActiveMatchCount(int clubNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
 
        try {
            conn = DBUtil.getConnection();
 
            String sql =
                "SELECT COUNT(*) " +
                "  FROM matches " +
                " WHERE status IN (1, 2) " +
                "   AND (home_num = ? OR away_num = ?)";
 
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, clubNum);
            rs = pstmt.executeQuery();
 
            return rs.next() ? rs.getInt(1) : 0;
 
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }
 
    // ── 내부 유틸 ───────────────────────────────────────────────────────
    private void rollback(Connection conn) {
        if (conn != null) { try { conn.rollback(); } catch (Exception ignored) {} }
    }
    
    /**
     * 알림 발송 내부 메서드
     *
     * notification_type 값은 팀원들과 협의해서 맞추세요.
     * 현재 코드에서는 아래 값을 사용합니다:
     *   3 = 팀 관련 알림 (클럽 해체)
     *   4 = 매치 취소 알림
     */
    private void sendDisbandNotifications(int clubNum,
                                          List<Integer> memberUserNums,
                                          List<Integer> opponentClubNums) throws Exception {
 
        Connection conn = null;
        PreparedStatement pstmt = null;
 
        try {
            conn = DBUtil.getConnection();
 
            // ── 6a. 내 클럽 팀원 전원에게 알림 ─────────────────────────
            if (!memberUserNums.isEmpty()) {
                String notiSql =
                    "INSERT INTO notification " +
                    "  (notification_num, user_num, title, content, notification_type, is_read, created_at) " +
                    "VALUES " +
                    "  (notification_seq.NEXTVAL, ?, ?, ?, 3, 0, SYSDATE)";
 
                pstmt = conn.prepareStatement(notiSql);
 
                for (int uid : memberUserNums) {
                    pstmt.setInt(1, uid);
                    pstmt.setString(2, "클럽이 해체되었습니다");
                    pstmt.setString(3,
                        "소속하셨던 클럽이 팀장에 의해 해체되었습니다. " +
                        "팀 기록은 보존되며, 다른 팀에 자유롭게 가입할 수 있습니다.");
                    pstmt.addBatch();
                }
                pstmt.executeBatch();
                close(pstmt); pstmt = null;
            }
 
            // ── 6b. 취소 매치 상대팀 팀원에게 알림 ─────────────────────
            if (!opponentClubNums.isEmpty()) {
                for (int oppClub : opponentClubNums) {
 
                    // 상대팀 활성 팀원 조회
                    String memberSql =
                        "SELECT user_num FROM clubs_member " +
                        " WHERE clubs_num = ? AND status = 1";
 
                    pstmt = conn.prepareStatement(memberSql);
                    pstmt.setInt(1, oppClub);
                    ResultSet rs = pstmt.executeQuery();
 
                    List<Integer> oppMembers = new ArrayList<Integer>();
                    while (rs.next()) {
                        oppMembers.add(rs.getInt("user_num"));
                    }
                    close(rs); close(pstmt); pstmt = null;
 
                    if (oppMembers.isEmpty()) continue;
 
                    String matchNotiSql =
                        "INSERT INTO notification " +
                        "  (notification_num, user_num, title, content, notification_type, is_read, created_at) " +
                        "VALUES " +
                        "  (notification_seq.NEXTVAL, ?, ?, ?, 4, 0, SYSDATE)";
 
                    pstmt = conn.prepareStatement(matchNotiSql);
                    for (int uid : oppMembers) {
                        pstmt.setInt(1, uid);
                        pstmt.setString(2, "예정된 매치가 취소되었습니다");
                        pstmt.setString(3,
                            "상대 팀이 해체되어 예정되어 있던 매치가 자동 취소되었습니다.");
                        pstmt.addBatch();
                    }
                    pstmt.executeBatch();
                    close(pstmt); pstmt = null;
                }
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
    
    /**
     * 해당 사용자가 해당 클럽의 팀장인지 확인.
     *
     * 팀장 판정 기준:
     * 1. clubs.user_num = userNum
     * 2. 또는 clubs_member.role = 2 and status = 1
     *
     * 권한 양도 후 clubs.user_num과 clubs_member.role 값이 잠깐 어긋나도
     * role=2 기준으로 팀장 권한을 인정한다.
     */
    public boolean isClubLeader(int clubNum, int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT COUNT(*) " +
                "  FROM clubs c " +
                " WHERE c.club_num = ? " +
                "   AND c.status <> 3 " +
                "   AND ( " +
                "         c.user_num = ? " +
                "         OR EXISTS ( " +
                "              SELECT 1 " +
                "                FROM clubs_member cm " +
                "               WHERE cm.clubs_num = c.club_num " +
                "                 AND cm.user_num = ? " +
                "                 AND cm.status = 1 " +
                "                 AND cm.role = 2 " +
                "         ) " +
                "       )";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, userNum);
            pstmt.setInt(3, userNum);

            rs = pstmt.executeQuery();

            return rs.next() && rs.getInt(1) > 0;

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
    

    /**
     * 클럽 가입 승인 후 인원 확인 — 정원이 다 찼으면 status = 2 (모집마감) 로 변경.
     *
     * 호출 시점:
     *   ClubJoinRequestDAO.approveJoinRequest() 트랜잭션 commit 직후
     *
     * 처리 조건:
     *   - clubs.status = 1 (모집중) 인 경우에만 업데이트
     *   - 현재 활성 인원(clubs_member.status=1) >= max_number 이면 status = 2
     *
     * @param clubNum 승인된 신청자가 소속된 클럽 번호
     */
    public void closeIfFull(int clubNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            // 현재 인원과 정원을 한 번에 조회
            String checkSql =
                "SELECT c.max_number, " +
                "       (SELECT COUNT(*) FROM clubs_member " +
                "         WHERE clubs_num = c.club_num AND status = 1) AS current_count " +
                "  FROM clubs c " +
                " WHERE c.club_num = ? " +
                "   AND c.status   = 1";   // 모집중일 때만 체크

            pstmt = conn.prepareStatement(checkSql);
            pstmt.setInt(1, clubNum);
            rs = pstmt.executeQuery();

            if (!rs.next()) {
                // 이미 모집마감/해체 상태이면 아무것도 안 함
                return;
            }

            int maxNumber    = rs.getInt("max_number");
            int currentCount = rs.getInt("current_count");

            close(rs);   rs   = null;
            close(pstmt); pstmt = null;

            if (currentCount < maxNumber) {
                return;   // 아직 자리 있음
            }

            // 정원 도달 → 모집마감
            String updateSql =
                "UPDATE clubs " +
                "   SET status     = 2, " +
                "       updated_at = SYSDATE " +
                " WHERE club_num  = ? " +
                "   AND status    = 1";   // 동시 요청 방어: 이미 바뀌었으면 skip

            pstmt = conn.prepareStatement(updateSql);
            pstmt.setInt(1, clubNum);
            pstmt.executeUpdate();

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

 // 클럽 티어 점수를 기준으로 티어 번호 반환
    public int getClubTier(long club_num) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        String sql = null;

        int tierScore = 0;
        int tier = 1;

        try {
            conn = DBUtil.getConnection();

            sql = """
                SELECT tier_score
                FROM clubs
                WHERE club_num = ?
                """;

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, club_num);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                tierScore = rs.getInt("tier_score");
            }

            // tier_score 기준 티어 계산
            if (tierScore <= 299) {
                tier = 1;       // Bronze
            } else if (tierScore <= 599) {
                tier = 2;       // Silver
            } else if (tierScore <= 999) {
                tier = 3;       // Gold
            } else if (tierScore <= 1499) {
                tier = 4;       // Platinum
            } else {
                tier = 5;       // Diamond
            }

        } catch (Exception e) {
            throw new Exception(e);
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return tier;
    }    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
}