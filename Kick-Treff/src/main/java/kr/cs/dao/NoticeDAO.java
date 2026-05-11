package kr.cs.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.cs.vo.InquiryVO;
import kr.cs.vo.NoticeVO;
import kr.util.DBUtil;

public class NoticeDAO {

	private static NoticeDAO instance = new NoticeDAO();
	private NoticeDAO() {}
	public static NoticeDAO getInstance() {
		return instance;
	}
	
	
	//공지사항 전체 개수 조회
	public int getNoticeCount() throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		String sql = null;
		int count = 0;
		
		try {
			conn = DBUtil.getConnection();
			sql = "SELECT COUNT(*) FROM notice";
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
	
	//공지사항 목록
	public List<NoticeVO> getNoticeList(int start, int end) throws Exception{
		List<NoticeVO> list = new ArrayList<>();
		
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		
		try {
			conn = DBUtil.getConnection();
			String sql = "SELECT * FROM ("
					+ "SELECT a.*,ROWNUM rnum FROM ("
					+ "SELECT * FROM notice ORDER BY notice_num DESC"
					+ ") a WHERE ROWNUM <= ?"
					+ ") WHERE rnum >=?";
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1,end);
			pstmt.setInt(2, start);
			
			rs = pstmt.executeQuery();
			
			while(rs.next()) {
				NoticeVO notice = new NoticeVO();
				
				notice.setNotice_num(rs.getInt("notice_num"));
				notice.setTitle(rs.getString("title"));
				notice.setContent(rs.getString("content"));
				notice.setCreated_at(rs.getDate("created_at"));
				notice.setUpdated_at(rs.getDate("updated_at"));
				
				list.add(notice);
				
			}
			
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(rs, pstmt, conn);
		}
		return list;
	}
	
	//공지사항 상세조회
	public NoticeVO getNoticeDetail(int notice_num) throws Exception{
		NoticeVO notice = null;
		
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		String sql = null;
		
		try {
			conn = DBUtil.getConnection();
			sql = "SELECT * FROM notice WHERE notice_num=?";
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, notice_num);
			
			rs = pstmt.executeQuery();
			
			if(rs.next()) {
				notice.setNotice_num(rs.getInt("notice_num"));
				notice.setTitle(rs.getString("title"));
				notice.setContent(rs.getString("content"));
				notice.setCreated_at(rs.getDate("created_at"));
				notice.setUpdated_at(rs.getDate("update_at"));
			}
			
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(rs, pstmt, conn);
		}
		return notice;
	}
	//공지 작성
	public void insertNotice(NoticeVO notice) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		String sql = null;
		try {
			conn = DBUtil.getConnection();
			sql = "INSERT INTO notice (notice_num,title,content,created_at)"
					+ "VALUES (notice_seq.NEXTVAL,?,?,SYSDATE)";
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, notice.getTitle());
			pstmt.setString(2, notice.getContent());
			pstmt.executeUpdate();
			
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(null, pstmt, conn);
		}
		
	}
	
	//공지사항 상세 조회 수정용
	public NoticeVO getNotice(int notice_num) throws Exception {
	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;
	    NoticeVO notice = null;
	    String sql = null;

	    try {
	        conn = DBUtil.getConnection();
	        
	        sql = "SELECT * FROM notice WHERE notice_num = ?";
	        pstmt = conn.prepareStatement(sql);
	        pstmt.setInt(1, notice_num);
	        
	        rs = pstmt.executeQuery();
	        
	        if (rs.next()) {
	            notice = new NoticeVO();
	            notice.setNotice_num(rs.getInt("notice_num"));
	            notice.setTitle(rs.getString("title"));
	            notice.setContent(rs.getString("content"));
	            notice.setCreated_at(rs.getDate("created_at"));
	            notice.setUpdated_at(rs.getDate("updated_at"));
	        }
	        
	    } catch (Exception e) {
	        throw new Exception(e);
	    } finally {
	        DBUtil.executeClose(rs, pstmt, conn);
	    }
	    
	    return notice;
	}
		
	//공지수정
	public void updateNotice(NoticeVO notice) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		String sql = null;
		
		try {
			
			conn= DBUtil.getConnection();
			sql = "UPDATE notice SET title = ?, content = ?, updated_at = SYSDATE"
					+ " WHERE notice_num=?";
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, notice.getTitle());
			pstmt.setString(2, notice.getContent());
			pstmt.setInt(3, notice.getNotice_num());
			
			pstmt.executeUpdate();
			
			
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(null, pstmt, conn);
		}
	}
	
	
	public void deleteNotice(int notice_num) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		String sql = null;
		
		try {
			conn = DBUtil.getConnection();
			sql = "DELETE FROM notice WHERE notice_num=?";
			
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, notice_num);
			pstmt.executeUpdate();
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(null, pstmt, conn);
		}
	}
	
	
	
	
	}
	
	

