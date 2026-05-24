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
	public int getNoticeCount(String searchType, String keyword) throws Exception {
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		String sql = null;
		String sub_sql = "";
		int cnt = 0;
		int count = 0;

		try {
			conn = DBUtil.getConnection();

			if(keyword != null && !"".equals(keyword.trim())) {
				if("title".equals(searchType)) {
					sub_sql = " WHERE title LIKE '%' || ? || '%' ";
				} else if("content".equals(searchType)) {
					sub_sql = " WHERE content LIKE '%' || ? || '%' ";
				} else {
					sub_sql = " WHERE title LIKE '%' || ? || '%' OR content LIKE '%' || ? || '%' ";
				}
			}

			sql = "SELECT COUNT(*) FROM notice" + sub_sql;

			pstmt = conn.prepareStatement(sql);

			if(keyword != null && !"".equals(keyword.trim())) {
				if("both".equals(searchType)) {
					pstmt.setString(++cnt, keyword);
					pstmt.setString(++cnt, keyword);
				} else {
					pstmt.setString(++cnt, keyword);
				}
			}

			rs = pstmt.executeQuery();

			if(rs.next()) {
				count = rs.getInt(1);
			}

		} finally {
			DBUtil.executeClose(rs, pstmt, conn);
		}

		return count;
	}
	
	//공지사항 목록
	public List<NoticeVO> getNoticeList(int start, int end,
			String searchType, String keyword) throws Exception {

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		List<NoticeVO> list = null;
		String sql = null;
		String sub_sql = "";
		int cnt = 0;

		try {
			conn = DBUtil.getConnection();

			if(keyword != null && !"".equals(keyword.trim())) {
				if("title".equals(searchType)) {
					sub_sql = " WHERE title LIKE '%' || ? || '%' ";
				} else if("content".equals(searchType)) {
					sub_sql = " WHERE content LIKE '%' || ? || '%' ";
				} else {
					sub_sql = " WHERE title LIKE '%' || ? || '%' OR content LIKE '%' || ? || '%' ";
				}
			}

			sql = "SELECT * FROM notice "
			    + sub_sql
			    + " ORDER BY notice_num DESC "
			    + " OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";

			pstmt = conn.prepareStatement(sql);

			if(keyword != null && !"".equals(keyword.trim())) {
				if("both".equals(searchType)) {
					pstmt.setString(++cnt, keyword);
					pstmt.setString(++cnt, keyword);
				} else {
					pstmt.setString(++cnt, keyword);
				}
			}

			pstmt.setInt(++cnt, start - 1);
			pstmt.setInt(++cnt, end - start + 1);

			rs = pstmt.executeQuery();
			list = new ArrayList<NoticeVO>();

			while(rs.next()) {
				NoticeVO notice = new NoticeVO();
				notice.setNotice_num(rs.getInt("notice_num"));
				notice.setTitle(rs.getString("title"));
				notice.setContent(rs.getString("content"));
				notice.setCreated_at(rs.getDate("created_at"));
				notice.setUpdated_at(rs.getDate("updated_at"));
				notice.setView_count(rs.getInt("view_count"));

				list.add(notice);
			}

		} finally {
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
	            notice = mapNotice(rs);
	            notice.setNotice_num(rs.getInt("notice_num"));
	            notice.setTitle(rs.getString("title"));
	            notice.setContent(rs.getString("content"));
	            notice.setCreated_at(rs.getDate("created_at"));
	            notice.setUpdated_at(rs.getDate("updated_at"));
	            notice.setView_count(rs.getInt("view_count"));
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
	
	public void updateNoticeViewCount(int notice_num) throws Exception {
	    Connection conn = null;
	    PreparedStatement pstmt = null;

	    try {
	        conn = DBUtil.getConnection();

	        String sql = "UPDATE notice SET view_count = NVL(view_count, 0) + 1 WHERE notice_num = ?";
	        pstmt = conn.prepareStatement(sql);
	        pstmt.setInt(1, notice_num);

	        pstmt.executeUpdate();

	    } finally {
	        DBUtil.executeClose(null, pstmt, conn);
	    }
	}

	public NoticeVO getPrevNotice(int notice_num) throws Exception {
	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;
	    NoticeVO notice = null;

	    try {
	        conn = DBUtil.getConnection();

	        String sql = ""
	                + "SELECT * FROM ( "
	                + "    SELECT notice_num, title, content, created_at, updated_at, view_count, status "
	                + "      FROM notice "
	                + "     WHERE status = 1 "
	                + "       AND notice_num < ? "
	                + "     ORDER BY notice_num DESC "
	                + ") WHERE ROWNUM = 1";

	        pstmt = conn.prepareStatement(sql);
	        pstmt.setInt(1, notice_num);

	        rs = pstmt.executeQuery();

	        if (rs.next()) {
	            notice = mapNotice(rs);
	        }

	    } finally {
	        DBUtil.executeClose(rs, pstmt, conn);
	    }

	    return notice;
	}

	public NoticeVO getNextNotice(int notice_num) throws Exception {
	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;
	    NoticeVO notice = null;

	    try {
	        conn = DBUtil.getConnection();

	        String sql = ""
	                + "SELECT * FROM ( "
	                + "    SELECT notice_num, title, content, created_at, updated_at, view_count, status "
	                + "      FROM notice "
	                + "     WHERE status = 1 "
	                + "       AND notice_num > ? "
	                + "     ORDER BY notice_num ASC "
	                + ") WHERE ROWNUM = 1";

	        pstmt = conn.prepareStatement(sql);
	        pstmt.setInt(1, notice_num);

	        rs = pstmt.executeQuery();

	        if (rs.next()) {
	            notice = mapNotice(rs);
	        }

	    } finally {
	        DBUtil.executeClose(rs, pstmt, conn);
	    }

	    return notice;
	}

	public List<NoticeVO> getRecentNoticeList(int limit) throws Exception {
	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;
	    List<NoticeVO> list = new ArrayList<>();

	    try {
	        conn = DBUtil.getConnection();

	        String sql = ""
	                + "SELECT * FROM ( "
	                + "    SELECT notice_num, title, content, created_at, updated_at, view_count, status "
	                + "      FROM notice "
	                + "     WHERE status = 1 "
	                + "     ORDER BY notice_num DESC "
	                + ") WHERE ROWNUM <= ?";

	        pstmt = conn.prepareStatement(sql);
	        pstmt.setInt(1, limit);

	        rs = pstmt.executeQuery();

	        while (rs.next()) {
	            list.add(mapNotice(rs));
	        }

	    } finally {
	        DBUtil.executeClose(rs, pstmt, conn);
	    }

	    return list;
	}

	private NoticeVO mapNotice(ResultSet rs) throws Exception {
	    NoticeVO notice = new NoticeVO();

	    notice.setNotice_num(rs.getInt("notice_num"));
	    notice.setTitle(rs.getString("title"));
	    notice.setContent(rs.getString("content"));
	    notice.setCreated_at(rs.getDate("created_at"));
	    notice.setUpdated_at(rs.getDate("updated_at"));
	    notice.setView_count(rs.getInt("view_count"));
	    notice.setStatus(rs.getInt("status"));

	    return notice;
	}
	
	
}
	
	

