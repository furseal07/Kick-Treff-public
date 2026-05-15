package kr.teamboard.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import kr.teamboard.vo.ClubBoardCommentVO;
import kr.teamboard.vo.ClubBoardVO;
import kr.util.DBUtil;

/**
 * 클럽 전용 게시판 DAO
 *
 * 사용 테이블:
 * - post
 * - comments
 * - clubs
 * - clubs_member
 * - users
 * - notification
 *
 * 카테고리:
 * 1 = 자유
 * 2 = 공지사항
 * 3 = 전술토론
 *
 * 삭제 정책:
 * - 팀 게시판 게시글 삭제: 물리 삭제
 * - 팀 게시판 댓글 삭제: 물리 삭제
 * - status 컬럼 사용 안 함
 */
public class ClubBoardDAO {

    public static final int CATEGORY_FREE = ClubBoardVO.CATEGORY_FREE;
    public static final int CATEGORY_NOTICE = ClubBoardVO.CATEGORY_NOTICE;
    public static final int CATEGORY_TACTIC = ClubBoardVO.CATEGORY_TACTIC;

    public static final int ROLE_MEMBER = 1;
    public static final int ROLE_LEADER = 2;

    private static final ClubBoardDAO instance = new ClubBoardDAO();

    public static ClubBoardDAO getInstance() {
        return instance;
    }

    private ClubBoardDAO() {}

    /**
     * 로그인 사용자가 현재 활동 중인 클럽 번호 조회.
     *
     * 반환:
     * - 소속 클럽 있음: clubs_num
     * - 소속 클럽 없음: 0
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
     * 클럽 이름 조회.
     */
    public String getClubName(int clubNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT name " +
                "  FROM clubs " +
                " WHERE club_num = ? " +
                "   AND status <> 3";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, clubNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getString("name");
            }

            return null;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 특정 사용자가 해당 클럽의 활동 중인 팀원인지 확인.
     */
    public boolean isActiveMember(int clubNum, int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT COUNT(*) " +
                "  FROM clubs_member cm " +
                "  JOIN clubs c ON c.club_num = cm.clubs_num " +
                " WHERE cm.clubs_num = ? " +
                "   AND cm.user_num = ? " +
                "   AND cm.status = 1 " +
                "   AND c.status <> 3";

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
     * 클럽 내 사용자 역할 조회.
     *
     * 반환:
     * - 1 = MEMBER
     * - 2 = LEADER
     * - 0 = 소속 아님
     */
    public int getMemberRole(int clubNum, int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT cm.role " +
                "  FROM clubs_member cm " +
                "  JOIN clubs c ON c.club_num = cm.clubs_num " +
                " WHERE cm.clubs_num = ? " +
                "   AND cm.user_num = ? " +
                "   AND cm.status = 1 " +
                "   AND c.status <> 3";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, clubNum);
            pstmt.setInt(2, userNum);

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
     * 카테고리별 게시글 수 조회.
     *
     * Map key:
     * - 0 = 전체
     * - 1 = 자유
     * - 2 = 공지사항
     * - 3 = 전술토론
     */
    public Map<Integer, Integer> getCategoryCounts(int clubNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        Map<Integer, Integer> map = new HashMap<Integer, Integer>();
        map.put(0, 0);
        map.put(CATEGORY_FREE, 0);
        map.put(CATEGORY_NOTICE, 0);
        map.put(CATEGORY_TACTIC, 0);

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT category, COUNT(*) cnt " +
                "  FROM post " +
                " WHERE club_num = ? " +
                " GROUP BY category";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, clubNum);

            rs = pstmt.executeQuery();

            int total = 0;

            while (rs.next()) {
                int category = rs.getInt("category");
                int count = rs.getInt("cnt");

                map.put(category, count);
                total += count;
            }

            map.put(0, total);

            return map;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 게시글 수 조회.
     *
     * category:
     * - 0이면 전체
     * - 1,2,3이면 해당 카테고리만
     *
     * keyfield:
     * - title
     * - content
     * - writer
     * - all
     */
    public int getBoardCount(
            int clubNum,
            int category,
            String keyfield,
            String keyword) throws Exception {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            ArrayList<Object> params = new ArrayList<Object>();
            StringBuilder sql = new StringBuilder();

            sql.append("SELECT COUNT(*) ");
            sql.append("  FROM post p ");
            sql.append("  JOIN users u ON u.user_num = p.user_num ");
            sql.append(" WHERE p.club_num = ? ");

            params.add(Integer.valueOf(clubNum));

            appendBoardCondition(sql, params, category, keyfield, keyword);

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

    /**
     * 게시글 목록 조회.
     *
     * Oracle 11g 호환 페이징:
     * - ROWNUM 사용
     *
     * 정렬:
     * - 공지사항 먼저
     * - 그 안에서는 최신순
     */
    public List<ClubBoardVO> getBoardList(
            int clubNum,
            int category,
            String keyfield,
            String keyword,
            int startRow,
            int endRow) throws Exception {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        List<ClubBoardVO> list = new ArrayList<ClubBoardVO>();

        try {
            conn = DBUtil.getConnection();

            ArrayList<Object> params = new ArrayList<Object>();
            StringBuilder inner = new StringBuilder();

            inner.append("SELECT p.board_num, ");
            inner.append("       p.user_num, ");
            inner.append("       p.club_num, ");
            inner.append("       p.category, ");
            inner.append("       p.title, ");
            inner.append("       p.content, ");
            inner.append("       NVL(p.view_count, 0) AS view_count, ");
            inner.append("       p.created_at, ");
            inner.append("       p.updated_at, ");
            inner.append("       p.image1, ");
            inner.append("       p.image2, ");
            inner.append("       p.image3, ");
            inner.append("       u.nickname, ");
            inner.append("       u.profile_image, ");
            inner.append("       c.name AS club_name, ");
            inner.append("       ( ");
            inner.append("           SELECT COUNT(*) ");
            inner.append("             FROM comments co ");
            inner.append("            WHERE co.board_num = p.board_num ");
            inner.append("       ) AS comment_count ");
            inner.append("  FROM post p ");
            inner.append("  JOIN users u ON u.user_num = p.user_num ");
            inner.append("  JOIN clubs c ON c.club_num = p.club_num ");
            inner.append(" WHERE p.club_num = ? ");

            params.add(Integer.valueOf(clubNum));

            appendBoardCondition(inner, params, category, keyfield, keyword);

            inner.append(" ORDER BY CASE WHEN p.category = 2 THEN 0 ELSE 1 END, ");
            inner.append("          p.board_num DESC ");

            String sql =
                "SELECT * " +
                "  FROM ( " +
                "        SELECT a.*, ROWNUM rnum " +
                "          FROM ( " + inner.toString() + " ) a " +
                "         WHERE ROWNUM <= ? " +
                "       ) " +
                " WHERE rnum >= ?";

            params.add(Integer.valueOf(endRow));
            params.add(Integer.valueOf(startRow));

            pstmt = conn.prepareStatement(sql);
            setParams(pstmt, params);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                list.add(mapBoard(rs));
            }

            return list;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 게시글 상세 조회.
     */
    public ClubBoardVO getBoard(int boardNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT p.board_num, " +
                "       p.user_num, " +
                "       p.club_num, " +
                "       p.category, " +
                "       p.title, " +
                "       p.content, " +
                "       NVL(p.view_count, 0) AS view_count, " +
                "       p.created_at, " +
                "       p.updated_at, " +
                "       p.image1, " +
                "       p.image2, " +
                "       p.image3, " +
                "       u.nickname, " +
                "       u.profile_image, " +
                "       c.name AS club_name, " +
                "       ( " +
                "           SELECT COUNT(*) " +
                "             FROM comments co " +
                "            WHERE co.board_num = p.board_num " +
                "       ) AS comment_count " +
                "  FROM post p " +
                "  JOIN users u ON u.user_num = p.user_num " +
                "  JOIN clubs c ON c.club_num = p.club_num " +
                " WHERE p.board_num = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, boardNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return mapBoard(rs);
            }

            return null;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 조회수 증가.
     *
     * 동일 사용자 중복 조회 방지는 Action에서 session으로 처리하고,
     * DAO는 단순 증가만 담당한다.
     */
    public void increaseViewCount(int boardNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "UPDATE post " +
                "   SET view_count = NVL(view_count, 0) + 1 " +
                " WHERE board_num = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, boardNum);

            pstmt.executeUpdate();

        } finally {
            DBUtil.executeClose(null, pstmt, conn);
        }
    }

    /**
     * 게시글 작성.
     *
     * 공지사항 작성 시 클럽원 전체에게 알림 등록.
     */
    public int insertBoard(ClubBoardVO board) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        int boardNum = 0;

        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            String seqSql = "SELECT post_seq.NEXTVAL FROM dual";

            pstmt = conn.prepareStatement(seqSql);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                boardNum = rs.getInt(1);
            }

            close(rs);
            close(pstmt);
            rs = null;
            pstmt = null;

            String sql =
                "INSERT INTO post ( " +
                "    board_num, " +
                "    user_num, " +
                "    club_num, " +
                "    category, " +
                "    title, " +
                "    content, " +
                "    view_count, " +
                "    created_at, " +
                "    image1, " +
                "    image2, " +
                "    image3 " +
                ") VALUES ( " +
                "    ?, ?, ?, ?, ?, ?, 0, SYSDATE, ?, ?, ? " +
                ")";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, boardNum);
            pstmt.setInt(2, board.getUserNum());
            pstmt.setInt(3, board.getClubNum());
            pstmt.setInt(4, board.getCategory());
            pstmt.setString(5, board.getTitle());
            pstmt.setString(6, board.getContent());
            pstmt.setString(7, board.getImage1());
            pstmt.setString(8, board.getImage2());
            pstmt.setString(9, board.getImage3());

            pstmt.executeUpdate();

            close(pstmt);
            pstmt = null;

            if (board.getCategory() == CATEGORY_NOTICE) {
                insertNoticeNotifications(
                        conn,
                        board.getClubNum(),
                        board.getUserNum(),
                        board.getTitle());
            }

            conn.commit();

            return boardNum;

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
     * 게시글 수정.
     *
     * 조건:
     * - 작성자 본인
     * - 해당 클럽 게시글
     *
     * 카테고리는 수정하지 않는다.
     */
    public int updateBoard(ClubBoardVO board) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "UPDATE post " +
                "   SET title = ?, " +
                "       content = ?, " +
                "       image1 = ?, " +
                "       image2 = ?, " +
                "       image3 = ?, " +
                "       updated_at = SYSDATE " +
                " WHERE board_num = ? " +
                "   AND user_num = ? " +
                "   AND club_num = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, board.getTitle());
            pstmt.setString(2, board.getContent());
            pstmt.setString(3, board.getImage1());
            pstmt.setString(4, board.getImage2());
            pstmt.setString(5, board.getImage3());
            pstmt.setInt(6, board.getBoardNum());
            pstmt.setInt(7, board.getUserNum());
            pstmt.setInt(8, board.getClubNum());

            return pstmt.executeUpdate();

        } finally {
            DBUtil.executeClose(null, pstmt, conn);
        }
    }

    /**
     * 게시글 물리 삭제.
     *
     * FK 제약 때문에 반드시 댓글 먼저 삭제 후 게시글 삭제.
     *
     * 조건:
     * - 작성자 본인
     * - 해당 클럽 게시글
     *
     * 반환:
     * - 1 = 삭제 성공
     * - 0 = 권한 없음 또는 대상 없음
     */
    public int deleteBoard(int boardNum, int userNum, int clubNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        int result = 0;

        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            String deleteCommentsSql =
                "DELETE FROM comments co " +
                " WHERE co.board_num = ? " +
                "   AND EXISTS ( " +
                "        SELECT 1 " +
                "          FROM post p " +
                "         WHERE p.board_num = co.board_num " +
                "           AND p.user_num = ? " +
                "           AND p.club_num = ? " +
                "   )";

            pstmt = conn.prepareStatement(deleteCommentsSql);
            pstmt.setInt(1, boardNum);
            pstmt.setInt(2, userNum);
            pstmt.setInt(3, clubNum);

            pstmt.executeUpdate();

            close(pstmt);
            pstmt = null;

            String deletePostSql =
                "DELETE FROM post " +
                " WHERE board_num = ? " +
                "   AND user_num = ? " +
                "   AND club_num = ?";

            pstmt = conn.prepareStatement(deletePostSql);
            pstmt.setInt(1, boardNum);
            pstmt.setInt(2, userNum);
            pstmt.setInt(3, clubNum);

            result = pstmt.executeUpdate();

            conn.commit();

            return result;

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
     * 댓글 목록 조회.
     *
     * 정렬:
     * - 작성 시간 오름차순
     * - comment_num 오름차순
     */
    public List<ClubBoardCommentVO> getCommentList(int boardNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        List<ClubBoardCommentVO> list = new ArrayList<ClubBoardCommentVO>();

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT co.comment_num, " +
                "       co.board_num, " +
                "       co.user_num, " +
                "       co.club_num, " +
                "       co.content, " +
                "       co.created_at, " +
                "       co.updated_at, " +
                "       u.nickname, " +
                "       u.profile_image " +
                "  FROM comments co " +
                "  JOIN users u ON u.user_num = co.user_num " +
                " WHERE co.board_num = ? " +
                " ORDER BY co.comment_num ASC";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, boardNum);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                ClubBoardCommentVO comment = new ClubBoardCommentVO();

                comment.setCommentNum(rs.getInt("comment_num"));
                comment.setBoardNum(rs.getInt("board_num"));
                comment.setUserNum(rs.getInt("user_num"));
                comment.setClubNum(rs.getInt("club_num"));
                comment.setContent(rs.getString("content"));
                comment.setCreatedAt(rs.getDate("created_at"));
                comment.setUpdatedAt(rs.getDate("updated_at"));
                comment.setNickname(rs.getString("nickname"));
                comment.setProfileImage(rs.getString("profile_image"));

                list.add(comment);
            }

            return list;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 댓글 작성.
     *
     * post에서 club_num을 다시 가져와 comments.club_num에 저장한다.
     * 이렇게 하면 조작된 clubNum으로 댓글이 들어가는 것을 막을 수 있다.
     */
    public int insertComment(ClubBoardCommentVO comment) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "INSERT INTO comments ( " +
                "    comment_num, " +
                "    board_num, " +
                "    user_num, " +
                "    club_num, " +
                "    content, " +
                "    created_at " +
                ") " +
                "SELECT comments_seq.NEXTVAL, " +
                "       p.board_num, " +
                "       ?, " +
                "       p.club_num, " +
                "       ?, " +
                "       SYSDATE " +
                "  FROM post p " +
                " WHERE p.board_num = ? " +
                "   AND p.club_num = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, comment.getUserNum());
            pstmt.setString(2, comment.getContent());
            pstmt.setInt(3, comment.getBoardNum());
            pstmt.setInt(4, comment.getClubNum());

            return pstmt.executeUpdate();

        } finally {
            DBUtil.executeClose(null, pstmt, conn);
        }
    }

    /**
     * 댓글 물리 삭제.
     *
     * 조건:
     * - 댓글 작성자 본인
     * - 해당 게시글
     * - 해당 클럽
     *
     * 반환:
     * - 1 = 삭제 성공
     * - 0 = 권한 없음 또는 대상 없음
     */
    public int deleteComment(
            int commentNum,
            int boardNum,
            int userNum,
            int clubNum) throws Exception {

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "DELETE FROM comments " +
                " WHERE comment_num = ? " +
                "   AND board_num = ? " +
                "   AND user_num = ? " +
                "   AND club_num = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, commentNum);
            pstmt.setInt(2, boardNum);
            pstmt.setInt(3, userNum);
            pstmt.setInt(4, clubNum);

            return pstmt.executeUpdate();

        } finally {
            DBUtil.executeClose(null, pstmt, conn);
        }
    }

    /**
     * 댓글 번호로 게시글 번호 조회.
     *
     * 댓글 삭제 후 상세 페이지로 redirect하기 위해 사용한다.
     */
    public int getCommentBoardNum(int commentNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT board_num " +
                "  FROM comments " +
                " WHERE comment_num = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, commentNum);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt("board_num");
            }

            return 0;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 게시글 검색 조건 추가.
     */
    private void appendBoardCondition(
            StringBuilder sql,
            ArrayList<Object> params,
            int category,
            String keyfield,
            String keyword) {

        if (isValidCategory(category)) {
            sql.append(" AND p.category = ? ");
            params.add(Integer.valueOf(category));
        }

        if (!hasText(keyword)) {
            return;
        }

        String kw = keyword.trim();

        if ("writer".equals(keyfield)) {
            sql.append(" AND u.nickname LIKE '%' || ? || '%' ");
            params.add(kw);

        } else if ("content".equals(keyfield)) {
            sql.append(" AND p.content LIKE '%' || ? || '%' ");
            params.add(kw);

        } else if ("all".equals(keyfield)) {
            sql.append(" AND ( ");
            sql.append("       p.title LIKE '%' || ? || '%' ");
            sql.append("       OR p.content LIKE '%' || ? || '%' ");
            sql.append("       OR u.nickname LIKE '%' || ? || '%' ");
            sql.append("     ) ");
            params.add(kw);
            params.add(kw);
            params.add(kw);

        } else {
            sql.append(" AND p.title LIKE '%' || ? || '%' ");
            params.add(kw);
        }
    }

    /**
     * ResultSet -> ClubBoardVO 변환.
     */
    private ClubBoardVO mapBoard(ResultSet rs) throws Exception {
        ClubBoardVO board = new ClubBoardVO();

        board.setBoardNum(rs.getInt("board_num"));
        board.setUserNum(rs.getInt("user_num"));
        board.setClubNum(rs.getInt("club_num"));
        board.setCategory(rs.getInt("category"));
        board.setTitle(rs.getString("title"));
        board.setContent(rs.getString("content"));
        board.setViewCount(rs.getInt("view_count"));
        board.setCreatedAt(rs.getDate("created_at"));
        board.setUpdatedAt(rs.getDate("updated_at"));
        board.setImage1(rs.getString("image1"));
        board.setImage2(rs.getString("image2"));
        board.setImage3(rs.getString("image3"));
        board.setNickname(rs.getString("nickname"));
        board.setProfileImage(rs.getString("profile_image"));
        board.setClubName(rs.getString("club_name"));
        board.setCommentCount(rs.getInt("comment_count"));

        return board;
    }

    /**
     * 공지사항 작성 시 클럽원 전체에게 알림 생성.
     *
     * notification_type = 5:
     * - 팀 게시판 공지 알림 용도로 사용
     */
    private void insertNoticeNotifications(
            Connection conn,
            int clubNum,
            int writerUserNum,
            String boardTitle) throws Exception {

        PreparedStatement pstmt = null;
        ResultSet rs = null;

        List<Integer> userNums = new ArrayList<Integer>();

        try {
            String memberSql =
                "SELECT user_num " +
                "  FROM clubs_member " +
                " WHERE clubs_num = ? " +
                "   AND status = 1";

            pstmt = conn.prepareStatement(memberSql);
            pstmt.setInt(1, clubNum);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                userNums.add(Integer.valueOf(rs.getInt("user_num")));
            }

            close(rs);
            close(pstmt);
            rs = null;
            pstmt = null;

            if (userNums.isEmpty()) {
                return;
            }

            String notificationSql =
                "INSERT INTO notification ( " +
                "    notification_num, " +
                "    user_num, " +
                "    title, " +
                "    content, " +
                "    notification_type, " +
                "    is_read, " +
                "    created_at " +
                ") VALUES ( " +
                "    notification_seq.NEXTVAL, ?, ?, ?, 5, 0, SYSDATE " +
                ")";

            pstmt = conn.prepareStatement(notificationSql);

            String title = "새 클럽 공지";
            String content = "클럽 게시판에 새 공지가 등록되었습니다: " + safeTitle(boardTitle);

            for (Integer userNum : userNums) {
                pstmt.setInt(1, userNum.intValue());
                pstmt.setString(2, title);
                pstmt.setString(3, content);
                pstmt.addBatch();
            }

            pstmt.executeBatch();

        } finally {
            close(rs);
            close(pstmt);
        }
    }

    private void setParams(PreparedStatement pstmt, ArrayList<Object> params) throws Exception {
        for (int i = 0; i < params.size(); i++) {
            Object param = params.get(i);

            if (param instanceof Integer) {
                pstmt.setInt(i + 1, ((Integer)param).intValue());
            } else {
                pstmt.setString(i + 1, String.valueOf(param));
            }
        }
    }

    private boolean isValidCategory(int category) {
        return category == CATEGORY_FREE
            || category == CATEGORY_NOTICE
            || category == CATEGORY_TACTIC;
    }

    private boolean hasText(String value) {
        return value != null && value.trim().length() > 0;
    }

    private String safeTitle(String title) {
        if (title == null) {
            return "";
        }

        String value = title.trim();

        if (value.length() > 60) {
            return value.substring(0, 60) + "...";
        }

        return value;
    }

    private void close(AutoCloseable closeable) {
        if (closeable == null) {
            return;
        }

        try {
            closeable.close();
        } catch (Exception ignored) {}
    }
}