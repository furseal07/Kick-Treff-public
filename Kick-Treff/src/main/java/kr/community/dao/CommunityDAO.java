package kr.community.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.community.vo.CommunityVO;
import kr.cs.dao.NoticeDAO;
import kr.util.DBUtil;

public class CommunityDAO {
	private static CommunityDAO instance = new CommunityDAO();
	private CommunityDAO() {}
	public static CommunityDAO getInstance() {
		return instance;
	}
	
	
	
	//게시글 수
	public int getBoardCount(String keyfield, String keyword, String category) throws Exception {
	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;
	    String sql = null;
	    String sub_sql = "";
	    int count = 0;
	    int cnt = 0;

	    try {
	        conn = DBUtil.getConnection();

	        if (keyword != null && !"".equals(keyword.trim())) {
	            if ("title".equals(keyfield)) {
	                sub_sql = " AND p.title LIKE '%' || ? || '%' ";
	            } else if ("writer".equals(keyfield)) {
	                sub_sql = " AND u.nickname LIKE '%' || ? || '%' ";
	            } else if ("all".equals(keyfield)) {
	                sub_sql = " AND (p.title LIKE '%' || ? || '%' OR u.nickname LIKE '%' || ? || '%') ";
	            }
	        }

	        sql = "SELECT COUNT(*) FROM post p "
	            + "JOIN users u ON p.user_num = u.user_num "
	            + "WHERE p.club_num IS NULL ";

	        if (category != null && !"all".equals(category)) {
	            sql += "AND p.category = ? ";
	        }

	        sql += sub_sql;

	        pstmt = conn.prepareStatement(sql);

	        if (category != null && !"all".equals(category)) {
	            pstmt.setInt(++cnt, Integer.parseInt(category));
	        }

	        if (keyword != null && !"".equals(keyword.trim())) {
	            if ("all".equals(keyfield)) {
	                pstmt.setString(++cnt, keyword);
	                pstmt.setString(++cnt, keyword);
	            } else {
	                pstmt.setString(++cnt, keyword);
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
	
	//게시글 목록
	public List<CommunityVO> getBoardList(
	        int start, int end,
	        String keyfield, String keyword,
	        String category) throws Exception {

	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;
	    String sql = null;
	    String sub_sql = "";
	    List<CommunityVO> list = null;
	    int cnt = 0;

	    try {
	        conn = DBUtil.getConnection();

	        if (keyword != null && !"".equals(keyword.trim())) {
	            if ("title".equals(keyfield)) {
	                sub_sql = " AND p.title LIKE '%' || ? || '%' ";
	            } else if ("writer".equals(keyfield)) {
	                sub_sql = " AND u.nickname LIKE '%' || ? || '%' ";
	            } else if ("all".equals(keyfield)) {
	                sub_sql = " AND (p.title LIKE '%' || ? || '%' OR u.nickname LIKE '%' || ? || '%') ";
	            }
	        }

	        sql = "SELECT p.board_num, p.user_num, p.club_num, p.category, "
	            + "p.title, p.content, p.view_count, p.created_at, p.updated_at, "
	            + "u.nickname "
	            + "FROM post p "
	            + "JOIN users u ON p.user_num = u.user_num "
	            + "WHERE p.club_num IS NULL ";

	        if (category != null && !"all".equals(category)) {
	            sql += "AND p.category = ? ";
	        }

	        sql += sub_sql
	             + "ORDER BY p.board_num DESC "
	             + "OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";

	        pstmt = conn.prepareStatement(sql);

	        if (category != null && !"all".equals(category)) {
	            pstmt.setInt(++cnt, Integer.parseInt(category));
	        }

	        if (keyword != null && !"".equals(keyword.trim())) {
	            if ("all".equals(keyfield)) {
	                pstmt.setString(++cnt, keyword);
	                pstmt.setString(++cnt, keyword);
	            } else {
	                pstmt.setString(++cnt, keyword);
	            }
	        }

	        pstmt.setInt(++cnt, start - 1);
	        pstmt.setInt(++cnt, end - start + 1);

	        rs = pstmt.executeQuery();

	        list = new ArrayList<CommunityVO>();

	        while (rs.next()) {
	            CommunityVO board = new CommunityVO();

	            board.setBoard_num(rs.getInt("board_num"));
	            board.setUser_num(rs.getLong("user_num"));
	            board.setCategory(rs.getInt("category"));
	            board.setTitle(rs.getString("title"));
	            board.setContent(rs.getString("content"));
	            board.setView_count(rs.getInt("view_count"));
	            board.setCreated_at(rs.getDate("created_at"));
	            board.setUpdated_at(rs.getDate("updated_at"));
	            board.setNickname(rs.getString("nickname"));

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
}
