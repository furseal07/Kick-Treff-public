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
	public int getBoardCount() throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		String sql = null;
		ResultSet rs = null;
		int count = 0;
		
		try {
			conn = DBUtil.getConnection();
			sql = "SELECT COUNT(*) FROM post WHERE club_num IS NULL";
			
			pstmt = conn.prepareStatement(sql);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				count = rs.getInt(1);
			}
			
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(rs, pstmt, conn);
		}
		
		return count;
	}
	
	//게시글 목록
		public List<CommunityVO> getBoardList(int start, int end) throws Exception{
			Connection conn = null;
			PreparedStatement pstmt = null;
			ResultSet rs = null;
			String sql = null;
			List<CommunityVO> list = null;
			
			try {
				conn = DBUtil.getConnection();
				sql = "SELECT p.board_num, p.user_num, p.club_num, p.category, "
					    + "p.title, p.content, p.view_count, p.created_at, p.updated_at, "
					    + "u.nickname "
					    + "FROM post p "
					    + "JOIN users u ON p.user_num = u.user_num "
					    + "WHERE p.club_num IS NULL "
					    + "ORDER BY p.board_num DESC "
					    + "OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";

					pstmt = conn.prepareStatement(sql);
					pstmt.setInt(1, start - 1);
					pstmt.setInt(2, end - start + 1);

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

					    // USERS 테이블에서 가져온 닉네임
					    board.setNickname(rs.getString("nickname"));

					    list.add(board);
					}
						 
				
			}catch(Exception e) {
				throw new Exception(e);
			}finally {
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
				sql = "INSERT INTO post (board_num, user_num, club_num,category,title,content"
						+ " ,view_count,created_at) VALUES (post_seq.nextval,?,NULL,?,?,?,0,SYSDATE)";
				
				pstmt = conn.prepareStatement(sql);
				pstmt.setLong(1, board.getUser_num());
				pstmt.setInt(2,board.getCategory());
				pstmt.setString(3, board.getTitle());
				pstmt.setString(4, board.getContent());
				pstmt.executeUpdate();
				
			}catch(Exception e) {
				throw new Exception(e);
			}finally {
				DBUtil.executeClose(null, pstmt, conn);
			}
		}
}
