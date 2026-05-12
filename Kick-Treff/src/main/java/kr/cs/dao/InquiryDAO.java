package kr.cs.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.cs.vo.InquiryVO;
import kr.util.DBUtil;

public class InquiryDAO {

	private static InquiryDAO instance = new InquiryDAO();
	
	public static InquiryDAO getInstance() {
		return instance;
	}
	
	private InquiryDAO() {
		
	}

	//문의 등록
		public void insertInquiry(InquiryVO inquiry) throws Exception{
			Connection conn = null;
			PreparedStatement pstmt = null;
			String sql = null;
			
			try {
				conn = DBUtil.getConnection();
				sql = "INSERT INTO inquiry (inquiry_num,user_num,title,content,created_at)"
						+ " VALUES (inquiry_seq.nextval,?,?,?,SYSDATE)";
				pstmt = conn.prepareStatement(sql);
				pstmt.setInt(1, inquiry.getUser_num());
				pstmt.setString(2,inquiry.getTitle());
				pstmt.setString(3, inquiry.getContent());
				
				pstmt.executeUpdate();
			}catch(Exception e) {
				throw new Exception(e);
			}finally {
				DBUtil.executeClose(null, pstmt, conn);
			}
		}
	
		
	//내 문의 목록
		public List<InquiryVO> getMyInquiry(int user_num) throws Exception{
			
			List<InquiryVO> list = new ArrayList<InquiryVO>();
			
			Connection conn = null;
			PreparedStatement pstmt = null;
			ResultSet rs = null;
			String sql = null;
			
			try {
				conn = DBUtil.getConnection();
				sql = "SELECT * FROM inquiry WHERE user_num = ? ORDER BY inquiry_num DESC";
				pstmt = conn.prepareStatement(sql);
				pstmt.setInt(1, user_num);
				
				rs = pstmt.executeQuery();
				
				while(rs.next()) {
					InquiryVO inquiry = new InquiryVO();
					
					inquiry.setInquiry_num(rs.getInt("inquiry_num"));
					inquiry.setUser_num(rs.getInt("user_num"));
					inquiry.setTitle(rs.getString("title"));
					inquiry.setContent(rs.getString("content"));
					inquiry.setAnswer(rs.getString("answer"));
					inquiry.setStatus(rs.getInt("status"));
					inquiry.setCreated_at(rs.getDate("created_at"));
					inquiry.setAnswer_at(rs.getDate("answer_at"));
					
					list.add(inquiry);
				}
			}catch(Exception e) {
				throw new Exception(e);
			}finally {
				DBUtil.executeClose(rs, pstmt, conn);
			}
			return list;
		}
		// 문의 상세 조회
		public InquiryVO getInquiry(int inquiry_num) throws Exception{
			InquiryVO inquiry = null;
			
			Connection conn = null;
			PreparedStatement pstmt = null;
			ResultSet rs = null;
			String sql = null;
			
			try {
				
				conn = DBUtil.getConnection();
				   sql = "SELECT i.*,u.nickname FROM inquiry i JOIN users u ON i.user_num = u.user_num "
				   		+ " WHERE inquiry_num=? ";
				            
		            
				pstmt = conn.prepareStatement(sql);
				pstmt.setInt(1, inquiry_num);
				
				rs = pstmt.executeQuery();
				
				if(rs.next()) {
					inquiry = new InquiryVO();
					
					inquiry.setInquiry_num(rs.getInt("inquiry_num"));
					inquiry.setUser_num(rs.getInt("user_num"));
					inquiry.setTitle(rs.getString("title"));
					inquiry.setContent(rs.getString("content"));
					inquiry.setAnswer(rs.getString("answer"));
					inquiry.setStatus(rs.getInt("status"));
					inquiry.setCreated_at(rs.getDate("created_at"));
					inquiry.setAnswer_at(rs.getDate("answer_at"));
					inquiry.setNickname(rs.getString("nickname"));
				}
				
			}catch(Exception e) {
				throw new Exception(e);
			}finally {
				DBUtil.executeClose(rs, pstmt, conn);
			}
		
		return inquiry;
		}
		

		// 문의 삭제
		public void deleteInquiry(int inquiry_num) throws Exception {
		    Connection conn = null;
		    PreparedStatement pstmt = null;
		    String sql = null;

		    try {
		        conn = DBUtil.getConnection();

		        sql = "DELETE FROM inquiry WHERE inquiry_num = ?";
		        pstmt = conn.prepareStatement(sql);
		        pstmt.setInt(1, inquiry_num);

		        pstmt.executeUpdate();

		    } catch (Exception e) {
		        throw new Exception(e);
		    } finally {
		        DBUtil.executeClose(null, pstmt, conn);
		    }
		}
		
		//관리자 문의 조회
		public List<InquiryVO> getAdminInquiryList() throws Exception {
		    List<InquiryVO> list = new ArrayList<InquiryVO>();

		    Connection conn = null;
		    PreparedStatement pstmt = null;
		    ResultSet rs = null;
		    String sql = null;

		    try {
		        conn = DBUtil.getConnection();

		        sql = "SELECT i.*,u.nickname FROM inquiry i JOIN users u ON i.user_num = u.user_num "
		            
		            + "ORDER BY inquiry_num DESC";

		        pstmt = conn.prepareStatement(sql);
		        rs = pstmt.executeQuery();

		        while (rs.next()) {
		            InquiryVO inquiry = new InquiryVO();

		            inquiry.setInquiry_num(rs.getInt("inquiry_num"));
		            inquiry.setUser_num(rs.getInt("user_num"));
		            inquiry.setTitle(rs.getString("title"));
		            inquiry.setContent(rs.getString("content"));
		            inquiry.setAnswer(rs.getString("answer"));
		            inquiry.setStatus(rs.getInt("status"));
		            inquiry.setCreated_at(rs.getDate("created_at"));
		            inquiry.setAnswer_at(rs.getDate("answer_at"));
		            inquiry.setNickname(rs.getString("nickname"));

		            list.add(inquiry);
		        }

		    } catch (Exception e) {
		        throw new Exception(e);
		    } finally {
		        DBUtil.executeClose(rs, pstmt, conn);
		    }

		    return list;
		}
		
		//관리자 답변 등록
		public void updateInquiryAnswer(int inquiry_num, String answer) throws Exception {
		    Connection conn = null;
		    PreparedStatement pstmt = null;
		    String sql = null;

		    try {
		        conn = DBUtil.getConnection();

		        sql = "UPDATE inquiry "
		            + "SET answer = ?, status = '2', answer_at = SYSDATE "
		            + "WHERE inquiry_num = ?";

		        pstmt = conn.prepareStatement(sql);
		        pstmt.setString(1, answer);
		        pstmt.setInt(2, inquiry_num);

		        pstmt.executeUpdate();

		    } catch (Exception e) {
		        throw new Exception(e);
		    } finally {
		        DBUtil.executeClose(null, pstmt, conn);
		    }
		}
		
		//미답변 문의수 구하기
		public int getPendingCount() throws Exception{
			Connection conn = null;
			PreparedStatement pstmt = null;
			ResultSet rs = null;
			String sql = null;
			
			int count = 0;
			
			try {
				conn = DBUtil.getConnection();
				sql = "SELECT COUNT(*) FROM inquiry WHERE status=1";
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
		//답변 완료 문의수 구하기
		public int getCompletedCount() throws Exception{
			Connection conn = null;
			PreparedStatement pstmt = null;
			String sql = null;
			ResultSet rs = null;
			
			int count = 0;
			try {
				conn = DBUtil.getConnection();
				sql = "SELECT COUNT(*) FROM inquiry WHERE status=2";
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
}
