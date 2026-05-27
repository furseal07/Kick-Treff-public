package kr.community.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.community.vo.CommunityCommentVO;
import kr.community.vo.CommunityVO;
import kr.cs.dao.NoticeDAO;
import kr.util.DBUtil;

public class CommunityDAO {
	private static CommunityDAO instance = new CommunityDAO();
	private CommunityDAO() {}
	public static CommunityDAO getInstance() {
		return instance;
	}
	
	
	
	// 게시글 수
	public int getBoardCount(String keyfield, String keyword, String category) throws Exception {
	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;

	    StringBuilder sql = new StringBuilder();
	    int count = 0;
	    int cnt = 0;

	    boolean hasKeyword = keyword != null && keyword.trim().length() > 0;
	    Integer categoryNo = parseCategory(category);

	    try {
	        conn = DBUtil.getConnection();

	        sql.append("SELECT COUNT(*) ");
	        sql.append("  FROM post p ");
	        sql.append("  JOIN users u ON p.user_num = u.user_num ");
	        sql.append(" WHERE p.club_num IS NULL ");

	        if (categoryNo != null) {
	            sql.append(" AND p.category = ? ");
	        }

	        if (hasKeyword) {
	            if ("writer".equals(keyfield)) {
	                sql.append(" AND u.nickname LIKE '%' || ? || '%' ");
	            } else if ("all".equals(keyfield)) {
	                sql.append(" AND (p.title LIKE '%' || ? || '%' OR u.nickname LIKE '%' || ? || '%') ");
	            } else {
	                sql.append(" AND p.title LIKE '%' || ? || '%' ");
	            }
	        }

	        pstmt = conn.prepareStatement(sql.toString());

	        if (categoryNo != null) {
	            pstmt.setInt(++cnt, categoryNo.intValue());
	        }

	        if (hasKeyword) {
	            if ("all".equals(keyfield)) {
	                pstmt.setString(++cnt, keyword.trim());
	                pstmt.setString(++cnt, keyword.trim());
	            } else {
	                pstmt.setString(++cnt, keyword.trim());
	            }
	        }

	        rs = pstmt.executeQuery();

	        if (rs.next()) {
	            count = rs.getInt(1);
	        }

	    } finally {
	        DBUtil.executeClose(rs, pstmt, conn);
	    }

	    return count;
	}
	
	// 게시글 목록
	public List<CommunityVO> getBoardList(
	        int start, int end,
	        String keyfield, String keyword,
	        String category,
	        String sort) throws Exception {

	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;

	    List<CommunityVO> list = new ArrayList<CommunityVO>();
	    StringBuilder sql = new StringBuilder();
	    int cnt = 0;

	    boolean hasKeyword = keyword != null && keyword.trim().length() > 0;
	    Integer categoryNo = parseCategory(category);

	    try {
	        conn = DBUtil.getConnection();

	        sql.append("SELECT * ");
	        sql.append("  FROM ( ");
	        sql.append("        SELECT a.*, ROWNUM rnum ");
	        sql.append("          FROM ( ");
	        sql.append("                SELECT p.board_num, ");
	        sql.append("                       p.user_num, ");
	        sql.append("                       p.club_num, ");
	        sql.append("                       p.category, ");
	        sql.append("                       p.title, ");
	        sql.append("                       p.content, ");
	        sql.append("                       p.view_count, ");
	        sql.append("                       p.created_at, ");
	        sql.append("                       p.updated_at, ");
	        sql.append("                       u.nickname, ");
	        sql.append("                       NVL(cc.comment_count, 0) AS comment_count ");
	        sql.append("                  FROM post p ");
	        sql.append("                  JOIN users u ON p.user_num = u.user_num ");
	        sql.append("                  LEFT JOIN ( ");
	        sql.append("                        SELECT board_num, COUNT(*) AS comment_count ");
	        sql.append("                          FROM comments ");
	        sql.append("                         GROUP BY board_num ");
	        sql.append("                  ) cc ON cc.board_num = p.board_num ");
	        sql.append("                 WHERE p.club_num IS NULL ");

	        if (categoryNo != null) {
	            sql.append(" AND p.category = ? ");
	        }

	        if (hasKeyword) {
	            if ("writer".equals(keyfield)) {
	                sql.append(" AND u.nickname LIKE '%' || ? || '%' ");
	            } else if ("all".equals(keyfield)) {
	                sql.append(" AND (p.title LIKE '%' || ? || '%' OR u.nickname LIKE '%' || ? || '%') ");
	            } else {
	                sql.append(" AND p.title LIKE '%' || ? || '%' ");
	            }
	        }

	        sql.append(getCommunityOrderBy(sort));

	        sql.append("          ) a ");
	        sql.append("         WHERE ROWNUM <= ? ");
	        sql.append("  ) ");
	        sql.append(" WHERE rnum >= ? ");

	        pstmt = conn.prepareStatement(sql.toString());

	        if (categoryNo != null) {
	            pstmt.setInt(++cnt, categoryNo.intValue());
	        }

	        if (hasKeyword) {
	            if ("all".equals(keyfield)) {
	                pstmt.setString(++cnt, keyword.trim());
	                pstmt.setString(++cnt, keyword.trim());
	            } else {
	                pstmt.setString(++cnt, keyword.trim());
	            }
	        }

	        pstmt.setInt(++cnt, end);
	        pstmt.setInt(++cnt, start);

	        rs = pstmt.executeQuery();

	        while (rs.next()) {
	            CommunityVO board = new CommunityVO();

	            board.setBoard_num(rs.getLong("board_num"));
	            board.setUser_num(rs.getLong("user_num"));

	            long clubNum = rs.getLong("club_num");
	            if (!rs.wasNull()) {
	                board.setClub_num(clubNum);
	            }

	            board.setCategory(rs.getInt("category"));
	            board.setTitle(rs.getString("title"));
	            board.setContent(rs.getString("content"));
	            board.setView_count(rs.getInt("view_count"));
	            board.setCreated_at(rs.getDate("created_at"));
	            board.setUpdated_at(rs.getDate("updated_at"));
	            board.setNickname(rs.getString("nickname"));
	            board.setComment_count(rs.getInt("comment_count"));

	            list.add(board);
	        }

	    } finally {
	        DBUtil.executeClose(rs, pstmt, conn);
	    }

	    return list;
	}
	//게시글 작성
		public void insertBoard(CommunityVO board) throws Exception{
			Connection conn = null;
			PreparedStatement pstmt = null;
			String sql = null;
			
			try {
				conn = DBUtil.getConnection();
				sql = "INSERT INTO post ("
					    + "board_num, user_num, club_num, category, title, content, "
					    + "view_count, created_at, updated_at, image1, image2, image3"
					    + ") VALUES ("
					    + "post_seq.nextval, ?, NULL, ?, ?, ?, "
					    + "0, SYSDATE, NULL, ?, ?, ?"
					    + ")";
				
				pstmt = conn.prepareStatement(sql);
				pstmt.setLong(1, board.getUser_num());
				pstmt.setInt(2, board.getCategory());
				pstmt.setString(3, board.getTitle());
				pstmt.setString(4, board.getContent());
				pstmt.setString(5, board.getImage1());
				pstmt.setString(6, board.getImage2());
				pstmt.setString(7, board.getImage3());
				pstmt.executeUpdate();
				
			}catch(Exception e) {
				throw new Exception(e);
			}finally {
				DBUtil.executeClose(null, pstmt, conn);
			}
		}
		
		
		//조회수 증가
		public void updateReadCount(long board_num) throws Exception{
			Connection conn = null;
			PreparedStatement pstmt = null;
			String sql = null;
			
			try {
				conn = DBUtil.getConnection();
				sql = "UPDATE post SET view_count = view_count + 1 WHERE board_num=?";
				pstmt = conn.prepareStatement(sql);
				pstmt.setLong(1, board_num);
				pstmt.executeUpdate();
			}catch(Exception e) {
				throw new Exception(e);
			}finally {
				DBUtil.executeClose(null, pstmt, conn);
			}
		}
		
		//상세조회
		public CommunityVO getBoardDetail(long board_num) throws Exception{
			Connection conn = null;
			PreparedStatement pstmt = null;
			ResultSet rs = null;
			String sql = null;
			CommunityVO community = null;
			try {
				conn = DBUtil.getConnection();
				sql = "SELECT p.*,u.nickname FROM post p JOIN users u ON p.user_num = u.user_num WHERE p.board_num=?";
				pstmt = conn.prepareStatement(sql);
				pstmt.setLong(1, board_num);
				rs = pstmt.executeQuery();
				
				if(rs.next()) {
					community = new CommunityVO();
					community.setBoard_num(rs.getLong("board_num"));
					community.setUser_num(rs.getLong("user_num"));
					community.setClub_num(rs.getLong("club_num"));
					community.setCategory(rs.getInt("category"));
					community.setTitle(rs.getString("title"));
					community.setContent(rs.getString("content"));
					community.setView_count(rs.getInt("view_count"));
					community.setCreated_at(rs.getDate("created_at"));
					community.setUpdated_at(rs.getDate("updated_at"));
					community.setImage1(rs.getString("image1"));
					community.setImage2(rs.getString("image2"));
					community.setImage3(rs.getString("image3"));
					community.setNickname(rs.getString("nickname"));
				}
			}catch(Exception e) {
				throw new Exception(e);
			}finally {
				DBUtil.executeClose(rs, pstmt, conn);
			}
			return community;
		}
		
		/* =========================================================
		 * 커뮤니티 오른쪽 패널 - 인기 게시글
		 * 조회수 높은 순 + 댓글 많은 순 + 최신순
		 * ========================================================= */
		public List<CommunityVO> getHotBoardList(int limit) throws Exception {
		    Connection conn = null;
		    PreparedStatement pstmt = null;
		    ResultSet rs = null;
		    List<CommunityVO> list = new ArrayList<CommunityVO>();

		    String sql = null;

		    try {
		        conn = DBUtil.getConnection();

		        sql = "SELECT * "
		            + "FROM ( "
		            + "    SELECT p.board_num, "
		            + "           p.user_num, "
		            + "           p.club_num, "
		            + "           p.category, "
		            + "           p.title, "
		            + "           p.content, "
		            + "           p.view_count, "
		            + "           p.created_at, "
		            + "           p.updated_at, "
		            + "           u.nickname, "
		            + "           NVL(cc.comment_count, 0) AS comment_count "
		            + "    FROM post p "
		            + "    JOIN users u ON p.user_num = u.user_num "
		            + "    LEFT JOIN ( "
		            + "        SELECT board_num, COUNT(*) AS comment_count "
		            + "        FROM comments "
		            + "        GROUP BY board_num "
		            + "    ) cc ON cc.board_num = p.board_num "
		            + "    WHERE p.club_num IS NULL "
		            + "    ORDER BY p.view_count DESC, "
		            + "             NVL(cc.comment_count, 0) DESC, "
		            + "             p.created_at DESC, "
		            + "             p.board_num DESC "
		            + ") "
		            + "WHERE ROWNUM <= ?";

		        pstmt = conn.prepareStatement(sql);
		        pstmt.setInt(1, limit);

		        rs = pstmt.executeQuery();

		        while (rs.next()) {
		            list.add(makeSideBoardVO(rs));
		        }

		    } finally {
		        DBUtil.executeClose(rs, pstmt, conn);
		    }

		    return list;
		}


		/* =========================================================
		 * 커뮤니티 오른쪽 패널 - 팀원 모집 급구
		 * category = 1 최신 모집글
		 * ========================================================= */
		public List<CommunityVO> getRecruitBoardList(int limit) throws Exception {
		    Connection conn = null;
		    PreparedStatement pstmt = null;
		    ResultSet rs = null;
		    List<CommunityVO> list = new ArrayList<CommunityVO>();

		    String sql = null;

		    try {
		        conn = DBUtil.getConnection();

		        sql = "SELECT * "
		            + "FROM ( "
		            + "    SELECT p.board_num, "
		            + "           p.user_num, "
		            + "           p.club_num, "
		            + "           p.category, "
		            + "           p.title, "
		            + "           p.content, "
		            + "           p.view_count, "
		            + "           p.created_at, "
		            + "           p.updated_at, "
		            + "           u.nickname, "
		            + "           NVL(cc.comment_count, 0) AS comment_count "
		            + "    FROM post p "
		            + "    JOIN users u ON p.user_num = u.user_num "
		            + "    LEFT JOIN ( "
		            + "        SELECT board_num, COUNT(*) AS comment_count "
		            + "        FROM comments "
		            + "        GROUP BY board_num "
		            + "    ) cc ON cc.board_num = p.board_num "
		            + "    WHERE p.club_num IS NULL "
		            + "      AND p.category = 1 "
		            + "    ORDER BY p.created_at DESC, "
		            + "             p.board_num DESC "
		            + ") "
		            + "WHERE ROWNUM <= ?";

		        pstmt = conn.prepareStatement(sql);
		        pstmt.setInt(1, limit);

		        rs = pstmt.executeQuery();

		        while (rs.next()) {
		            list.add(makeSideBoardVO(rs));
		        }

		    } finally {
		        DBUtil.executeClose(rs, pstmt, conn);
		    }

		    return list;
		}


		/* 오른쪽 패널용 VO 매핑 */
		private CommunityVO makeSideBoardVO(ResultSet rs) throws Exception {
		    CommunityVO board = new CommunityVO();

		    board.setBoard_num(rs.getLong("board_num"));
		    board.setUser_num(rs.getLong("user_num"));

		    long clubNum = rs.getLong("club_num");
		    if (!rs.wasNull()) {
		        board.setClub_num(clubNum);
		    }

		    board.setCategory(rs.getInt("category"));
		    board.setTitle(rs.getString("title"));
		    board.setContent(rs.getString("content"));
		    board.setView_count(rs.getInt("view_count"));
		    board.setCreated_at(rs.getDate("created_at"));
		    board.setUpdated_at(rs.getDate("updated_at"));
		    board.setNickname(rs.getString("nickname"));
		    board.setComment_count(rs.getInt("comment_count"));

		    return board;
		}
		/* =========================================================
		 * 자유게시판 댓글 목록 조회
		 * - 작성 시간 오름차순
		 * - 단일 레벨 댓글
		 * ========================================================= */
		public List<CommunityCommentVO> getCommentList(long boardNum) throws Exception {
		    Connection conn = null;
		    PreparedStatement pstmt = null;
		    ResultSet rs = null;

		    List<CommunityCommentVO> list = new ArrayList<CommunityCommentVO>();

		    String sql = null;

		    try {
		        conn = DBUtil.getConnection();

		        sql = "SELECT c.comment_num, "
		            + "       c.board_num, "
		            + "       c.user_num, "
		            + "       c.club_num, "
		            + "       c.content, "
		            + "       c.created_at, "
		            + "       c.updated_at, "
		            + "       u.nickname, "
		            + "       u.profile_image "
		            + "  FROM comments c "
		            + "  JOIN users u ON u.user_num = c.user_num "
		            + " WHERE c.board_num = ? "
		            + " ORDER BY c.created_at ASC, c.comment_num ASC";

		        pstmt = conn.prepareStatement(sql);
		        pstmt.setLong(1, boardNum);

		        rs = pstmt.executeQuery();

		        while (rs.next()) {
		            CommunityCommentVO comment = new CommunityCommentVO();

		            comment.setCommentNum(rs.getLong("comment_num"));
		            comment.setBoardNum(rs.getLong("board_num"));
		            comment.setUserNum(rs.getLong("user_num"));

		            long clubNum = rs.getLong("club_num");
		            if (!rs.wasNull()) {
		                comment.setClubNum(clubNum);
		            }

		            comment.setContent(rs.getString("content"));
		            comment.setCreatedAt(rs.getTimestamp("created_at"));
		            comment.setUpdatedAt(rs.getTimestamp("updated_at"));
		            comment.setNickname(rs.getString("nickname"));
		            comment.setProfileImage(rs.getString("profile_image"));

		            list.add(comment);
		        }

		    } finally {
		        DBUtil.executeClose(rs, pstmt, conn);
		    }

		    return list;
		}


		/* =========================================================
		 * 자유게시판 댓글 작성
		 * - 통합 자유게시판 글만 대상: post.club_num IS NULL
		 * - comments.club_num은 NULL로 저장
		 * ========================================================= */
		public int insertComment(long boardNum, long userNum, String content) throws Exception {
		    Connection conn = null;
		    PreparedStatement pstmt = null;

		    String sql = null;

		    try {
		        conn = DBUtil.getConnection();

		        sql = "INSERT INTO comments ( "
		            + "    comment_num, board_num, user_num, club_num, content, created_at "
		            + ") "
		            + "SELECT comments_seq.NEXTVAL, "
		            + "       p.board_num, "
		            + "       ?, "
		            + "       NULL, "
		            + "       ?, "
		            + "       SYSDATE "
		            + "  FROM post p "
		            + " WHERE p.board_num = ? "
		            + "   AND p.club_num IS NULL";

		        pstmt = conn.prepareStatement(sql);
		        pstmt.setLong(1, userNum);
		        pstmt.setString(2, content);
		        pstmt.setLong(3, boardNum);

		        return pstmt.executeUpdate();

		    } finally {
		        DBUtil.executeClose(null, pstmt, conn);
		    }
		}


		/* =========================================================
		 * 자유게시판 댓글 삭제
		 * - 작성자 본인만 삭제
		 * - 현재 DB 구조 기준 물리 삭제
		 * ========================================================= */
		public int deleteComment(long commentNum, long boardNum, long userNum) throws Exception {
		    Connection conn = null;
		    PreparedStatement pstmt = null;

		    String sql = null;

		    try {
		        conn = DBUtil.getConnection();

		        sql = "DELETE FROM comments "
		            + " WHERE comment_num = ? "
		            + "   AND board_num = ? "
		            + "   AND user_num = ?";

		        pstmt = conn.prepareStatement(sql);
		        pstmt.setLong(1, commentNum);
		        pstmt.setLong(2, boardNum);
		        pstmt.setLong(3, userNum);

		        return pstmt.executeUpdate();

		    } finally {
		        DBUtil.executeClose(null, pstmt, conn);
		    }
		}
		/* 자유게시판 정렬 조건 */
		private String getCommunityOrderBy(String sort) {
		    if ("views".equals(sort)) {
		        return " ORDER BY p.view_count DESC, p.created_at DESC, p.board_num DESC ";
		    }

		    if ("comment".equals(sort)) {
		        return " ORDER BY comment_count DESC, p.created_at DESC, p.board_num DESC ";
		    }

		    return " ORDER BY p.created_at DESC, p.board_num DESC ";
		}


		/* category 파라미터 정리
		 * all      → null
		 * 0/free   → 자유
		 * 1/recruit→ 팀원 모집
		 * 2/info   → 정보
		 * 3/review → 경기 후기
		 */
		private Integer parseCategory(String category) {
		    if (category == null || category.trim().length() == 0 || "all".equals(category)) {
		        return null;
		    }

		    if ("free".equals(category)) {
		        return Integer.valueOf(0);
		    }

		    if ("recruit".equals(category)) {
		        return Integer.valueOf(1);
		    }

		    if ("info".equals(category)) {
		        return Integer.valueOf(2);
		    }

		    if ("review".equals(category)) {
		        return Integer.valueOf(3);
		    }

		    try {
		        int value = Integer.parseInt(category);

		        if (value >= 0 && value <= 3) {
		            return Integer.valueOf(value);
		        }

		        return null;
		    } catch (Exception e) {
		        return null;
		    }
		}
		/* =========================================================
		 * 자유게시판 이전글
		 * - 현재 글보다 board_num이 작은 글 중 가장 최신 글
		 * - 통합 자유게시판 글만 대상: club_num IS NULL
		 * ========================================================= */
		public CommunityVO getPrevPost(long boardNum) throws Exception {
		    Connection conn = null;
		    PreparedStatement pstmt = null;
		    ResultSet rs = null;

		    CommunityVO post = null;

		    String sql = null;

		    try {
		        conn = DBUtil.getConnection();

		        sql = "SELECT * "
		            + "  FROM ( "
		            + "        SELECT p.board_num, "
		            + "               p.user_num, "
		            + "               p.club_num, "
		            + "               p.category, "
		            + "               p.title, "
		            + "               p.content, "
		            + "               p.view_count, "
		            + "               p.created_at, "
		            + "               p.updated_at, "
		            + "               u.nickname "
		            + "          FROM post p "
		            + "          JOIN users u ON u.user_num = p.user_num "
		            + "         WHERE p.club_num IS NULL "
		            + "           AND p.board_num < ? "
		            + "         ORDER BY p.board_num DESC "
		            + "       ) "
		            + " WHERE ROWNUM = 1";

		        pstmt = conn.prepareStatement(sql);
		        pstmt.setLong(1, boardNum);

		        rs = pstmt.executeQuery();

		        if (rs.next()) {
		            post = makeMovePostVO(rs);
		        }

		    } finally {
		        DBUtil.executeClose(rs, pstmt, conn);
		    }

		    return post;
		}


		/* =========================================================
		 * 자유게시판 다음글
		 * - 현재 글보다 board_num이 큰 글 중 가장 가까운 글
		 * - 통합 자유게시판 글만 대상: club_num IS NULL
		 * ========================================================= */
		public CommunityVO getNextPost(long boardNum) throws Exception {
		    Connection conn = null;
		    PreparedStatement pstmt = null;
		    ResultSet rs = null;

		    CommunityVO post = null;

		    String sql = null;

		    try {
		        conn = DBUtil.getConnection();

		        sql = "SELECT * "
		            + "  FROM ( "
		            + "        SELECT p.board_num, "
		            + "               p.user_num, "
		            + "               p.club_num, "
		            + "               p.category, "
		            + "               p.title, "
		            + "               p.content, "
		            + "               p.view_count, "
		            + "               p.created_at, "
		            + "               p.updated_at, "
		            + "               u.nickname "
		            + "          FROM post p "
		            + "          JOIN users u ON u.user_num = p.user_num "
		            + "         WHERE p.club_num IS NULL "
		            + "           AND p.board_num > ? "
		            + "         ORDER BY p.board_num ASC "
		            + "       ) "
		            + " WHERE ROWNUM = 1";

		        pstmt = conn.prepareStatement(sql);
		        pstmt.setLong(1, boardNum);

		        rs = pstmt.executeQuery();

		        if (rs.next()) {
		            post = makeMovePostVO(rs);
		        }

		    } finally {
		        DBUtil.executeClose(rs, pstmt, conn);
		    }

		    return post;
		}


		/* =========================================================
		 * 자유게시판 게시글 수정
		 * - 작성자 본인만 수정
		 * - 제목 / 본문 / 카테고리 / 첨부 이미지 3개 수정
		 * ========================================================= */
		public int updateBoard(CommunityVO board) throws Exception {
		    Connection conn = null;
		    PreparedStatement pstmt = null;

		    String sql = null;

		    try {
		        conn = DBUtil.getConnection();

		        sql = "UPDATE post "
		            + "   SET category = ?, "
		            + "       title = ?, "
		            + "       content = ?, "
		            + "       image1 = ?, "
		            + "       image2 = ?, "
		            + "       image3 = ?, "
		            + "       updated_at = SYSDATE "
		            + " WHERE board_num = ? "
		            + "   AND user_num = ? "
		            + "   AND club_num IS NULL";

		        pstmt = conn.prepareStatement(sql);
		        pstmt.setInt(1, board.getCategory());
		        pstmt.setString(2, board.getTitle());
		        pstmt.setString(3, board.getContent());
		        pstmt.setString(4, board.getImage1());
		        pstmt.setString(5, board.getImage2());
		        pstmt.setString(6, board.getImage3());
		        pstmt.setLong(7, board.getBoard_num());
		        pstmt.setLong(8, board.getUser_num());

		        return pstmt.executeUpdate();

		    } finally {
		        DBUtil.executeClose(null, pstmt, conn);
		    }
		}


		/* =========================================================
		 * 자유게시판 게시글 작성자 확인
		 * ========================================================= */
		public boolean isBoardWriter(long boardNum, long userNum) throws Exception {
		    Connection conn = null;
		    PreparedStatement pstmt = null;
		    ResultSet rs = null;

		    String sql = null;

		    try {
		        conn = DBUtil.getConnection();

		        sql = "SELECT COUNT(*) "
		            + "  FROM post "
		            + " WHERE board_num = ? "
		            + "   AND user_num = ? "
		            + "   AND club_num IS NULL";

		        pstmt = conn.prepareStatement(sql);
		        pstmt.setLong(1, boardNum);
		        pstmt.setLong(2, userNum);

		        rs = pstmt.executeQuery();

		        if (rs.next()) {
		            return rs.getInt(1) > 0;
		        }

		        return false;

		    } finally {
		        DBUtil.executeClose(rs, pstmt, conn);
		    }
		}


		/* 이전글/다음글 VO 매핑 */
		private CommunityVO makeMovePostVO(ResultSet rs) throws Exception {
		    CommunityVO post = new CommunityVO();

		    post.setBoard_num(rs.getLong("board_num"));
		    post.setUser_num(rs.getLong("user_num"));

		    long clubNum = rs.getLong("club_num");
		    if (!rs.wasNull()) {
		        post.setClub_num(clubNum);
		    }

		    post.setCategory(rs.getInt("category"));
		    post.setTitle(rs.getString("title"));
		    post.setContent(rs.getString("content"));
		    post.setView_count(rs.getInt("view_count"));
		    post.setCreated_at(rs.getDate("created_at"));
		    post.setUpdated_at(rs.getDate("updated_at"));
		    post.setNickname(rs.getString("nickname"));

		    return post;
		}
		
		/* =========================================================
		 * 자유게시판 게시글 삭제
		 * - 작성자 본인만 삭제
		 * - 통합 자유게시판 글만 대상: club_num IS NULL
		 * - FK 제약 때문에 자식 테이블부터 삭제
		 *
		 * 삭제 순서:
		 * 1. ZBOARD_CHAT      : 게시글 채팅방의 채팅 메시지
		 * 2. ZBOARD_CHATROOM  : 게시글에 연결된 채팅방
		 * 3. COMMENTS         : 게시글 댓글
		 * 4. POST             : 게시글 본문
		 * ========================================================= */
		public int deleteBoard(long boardNum, long userNum) throws Exception {
		    Connection conn = null;
		    PreparedStatement pstmt = null;

		    String sql = null;

		    try {
		        conn = DBUtil.getConnection();
		        conn.setAutoCommit(false);

		        /*
		         * 1. 게시글 채팅방에 속한 채팅 메시지 삭제
		         * ZBOARD_CHAT.chatroom_num -> ZBOARD_CHATROOM.chatroom_num
		         */
		        sql = "DELETE FROM zboard_chat "
		            + " WHERE chatroom_num IN ( "
		            + "       SELECT chatroom_num "
		            + "         FROM zboard_chatroom "
		            + "        WHERE board_num = ? "
		            + " )";

		        pstmt = conn.prepareStatement(sql);
		        pstmt.setLong(1, boardNum);
		        pstmt.executeUpdate();

		        closeStatement(pstmt);
		        pstmt = null;

		        /*
		         * 2. 게시글에 연결된 채팅방 삭제
		         * ZBOARD_CHATROOM.board_num -> POST.board_num
		         */
		        sql = "DELETE FROM zboard_chatroom "
		            + " WHERE board_num = ?";

		        pstmt = conn.prepareStatement(sql);
		        pstmt.setLong(1, boardNum);
		        pstmt.executeUpdate();

		        closeStatement(pstmt);
		        pstmt = null;

		        /*
		         * 3. 댓글 삭제
		         * COMMENTS.board_num -> POST.board_num
		         */
		        sql = "DELETE FROM comments "
		            + " WHERE board_num = ?";

		        pstmt = conn.prepareStatement(sql);
		        pstmt.setLong(1, boardNum);
		        pstmt.executeUpdate();

		        closeStatement(pstmt);
		        pstmt = null;

		        /*
		         * 4. 게시글 삭제
		         * 작성자 본인 글 + 통합 자유게시판 글만 삭제
		         */
		        sql = "DELETE FROM post "
		            + " WHERE board_num = ? "
		            + "   AND user_num = ? "
		            + "   AND club_num IS NULL";

		        pstmt = conn.prepareStatement(sql);
		        pstmt.setLong(1, boardNum);
		        pstmt.setLong(2, userNum);

		        int result = pstmt.executeUpdate();

		        if (result > 0) {
		            conn.commit();
		        } else {
		            conn.rollback();
		        }

		        return result;

		    } catch (Exception e) {
		        if (conn != null) {
		            try {
		                conn.rollback();
		            } catch (Exception ignored) {}
		        }

		        throw e;

		    } finally {
		        closeStatement(pstmt);

		        if (conn != null) {
		            try {
		                conn.setAutoCommit(true);
		            } catch (Exception ignored) {}
		        }

		        DBUtil.executeClose(null, null, conn);
		    }
		}
		private void closeStatement(PreparedStatement pstmt) {
		    if (pstmt != null) {
		        try {
		            pstmt.close();
		        } catch (Exception ignored) {}
		    }
		}
}
