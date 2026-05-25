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
	public void insertInquiry(InquiryVO inquiry) throws Exception {
	    Connection conn = null;
	    PreparedStatement pstmt = null;

	    try {
	        conn = DBUtil.getConnection();
	        conn.setAutoCommit(false);

	        // 1) 문의 insert
	        String sql = ""
	                + "INSERT INTO inquiry ("
	                + " inquiry_num, user_num, inquiry_type, title, content, image1, image2, image3, status, created_at"
	                + ") VALUES ("
	                + " inquiry_seq.nextval, ?, ?, ?, ?, ?, ?, ?, 1, SYSDATE"
	                + ")";

	        pstmt = conn.prepareStatement(sql);
	        pstmt.setLong(1, inquiry.getUser_num());
	        pstmt.setInt(2, inquiry.getInquiry_type());
	        pstmt.setString(3, inquiry.getTitle());
	        pstmt.setString(4, inquiry.getContent());
	        pstmt.setString(5, inquiry.getImage1());
	        pstmt.setString(6, inquiry.getImage2());
	        pstmt.setString(7, inquiry.getImage3());
	        pstmt.executeUpdate();

	        DBUtil.executeClose(null, pstmt, null);
	        pstmt = null;

	        // 2) admin 전체에게 알림 insert
	        String notiSql = ""
	                + "INSERT INTO notification ("
	                + "    notification_num, user_num, title, content,"
	                + "    notification_type, is_read, created_at"
	                + ") SELECT"
	                + "    notification_seq.NEXTVAL, user_num, ?, ?,"
	                + "    9, 0, SYSDATE"
	                + "  FROM users WHERE role = 9";

	        pstmt = conn.prepareStatement(notiSql);
	        pstmt.setString(1, "새 1:1 문의가 접수되었습니다.");
	        pstmt.setString(2, inquiry.getTitle());
	        pstmt.executeUpdate();

	        conn.commit();

	    } catch (Exception e) {
	        if (conn != null) {
	            try { conn.rollback(); } catch (Exception ignored) {}
	        }
	        throw e;
	    } finally {
	        if (conn != null) {
	            try { conn.setAutoCommit(true); } catch (Exception ignored) {}
	        }
	        DBUtil.executeClose(null, pstmt, conn);
	    }
	}
	
		
	// 내 문의 목록
	public List<InquiryVO> getMyInquiryList(long user_num,
	        int start,
	        int end,
	        String status,
	        String searchType,
	        String keyword) throws Exception {

	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;
	    StringBuilder sql = new StringBuilder();
	    List<InquiryVO> list = new ArrayList<InquiryVO>();
	    int cnt = 0;

	    try {
	        conn = DBUtil.getConnection();

	        sql.append("SELECT * FROM ( ");
	        sql.append(" SELECT a.*, rownum rnum FROM ( ");
	        sql.append("  SELECT * FROM inquiry ");
	        sql.append("  WHERE user_num = ? ");
	        sql.append("  AND status <> 3 ");

	        // 답변 대기 / 답변 완료 탭 필터
	        if (status != null && !"".equals(status)) {
	            sql.append("  AND status = ? ");
	        }

	        // 검색 조건
	        if (keyword != null && !"".equals(keyword)) {
	            if ("title".equals(searchType)) {
	                sql.append("  AND title LIKE ? ");
	            } else if ("content".equals(searchType)) {
	                sql.append("  AND content LIKE ? ");
	            } else {
	                sql.append("  AND (title LIKE ? OR content LIKE ?) ");
	            }
	        }

	        sql.append("  ORDER BY inquiry_num DESC ");
	        sql.append(" ) a ");
	        sql.append(") WHERE rnum >= ? AND rnum <= ? ");

	        pstmt = conn.prepareStatement(sql.toString());

	        pstmt.setLong(++cnt, user_num);

	        if (status != null && !"".equals(status)) {
	            pstmt.setInt(++cnt, Integer.parseInt(status));
	        }

	        if (keyword != null && !"".equals(keyword)) {
	            if ("title".equals(searchType) || "content".equals(searchType)) {
	                pstmt.setString(++cnt, "%" + keyword + "%");
	            } else {
	                pstmt.setString(++cnt, "%" + keyword + "%");
	                pstmt.setString(++cnt, "%" + keyword + "%");
	            }
	        }

	        pstmt.setInt(++cnt, start);
	        pstmt.setInt(++cnt, end);

	        rs = pstmt.executeQuery();

	        while (rs.next()) {
	            InquiryVO inquiry = new InquiryVO();

	            inquiry.setInquiry_num(rs.getLong("inquiry_num"));
	            inquiry.setUser_num(rs.getLong("user_num"));
	            inquiry.setTitle(rs.getString("title"));
	            inquiry.setContent(rs.getString("content"));
	            inquiry.setAnswer(rs.getString("answer"));
	            inquiry.setStatus(rs.getInt("status"));
	            inquiry.setCreated_at(rs.getDate("created_at"));
	            inquiry.setAnswer_at(rs.getDate("answer_at"));

	            list.add(inquiry);
	        }

	    } catch (Exception e) {
	        throw new Exception(e);
	    } finally {
	        DBUtil.executeClose(rs, pstmt, conn);
	    }

	    return list;
	}
		// 문의 상세 조회
		public InquiryVO getInquiry(long inquiry_num) throws Exception{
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
				pstmt.setLong(1, inquiry_num);
				
				rs = pstmt.executeQuery();
				
				if(rs.next()) {
					inquiry = new InquiryVO();
					
					inquiry.setInquiry_num(rs.getLong("inquiry_num"));
					inquiry.setUser_num(rs.getLong("user_num"));
					inquiry.setTitle(rs.getString("title"));
					inquiry.setContent(rs.getString("content"));
					inquiry.setAnswer(rs.getString("answer"));
					inquiry.setStatus(rs.getInt("status"));
					inquiry.setCreated_at(rs.getDate("created_at"));
					inquiry.setAnswer_at(rs.getDate("answer_at"));
					inquiry.setNickname(rs.getString("nickname"));
					inquiry.setInquiry_type(rs.getInt("inquiry_type"));
					inquiry.setImage1(rs.getString("image1"));
					inquiry.setImage2(rs.getString("image2"));
					inquiry.setImage3(rs.getString("image3"));
				}
				
			}catch(Exception e) {
				throw new Exception(e);
			}finally {
				DBUtil.executeClose(rs, pstmt, conn);
			}
		
		return inquiry;
		}
		
		
		//관리자) 문의 갯수
		public int getInquiryCount(String status, String searchType,String keyword) throws Exception{
			Connection conn = null;
			PreparedStatement pstmt = null;
			ResultSet rs = null;
			String sql = null;
			String sub_sql = "";
			int count = 0;
			int cnt = 0;
			try {
				conn = DBUtil.getConnection();
				if(status != null && !"".equals(status)) {
					sub_sql += "WHERE i.status = ?";
				}
				
				if(keyword != null && !"".equals(keyword)) {
					if("title".equals(searchType)) {
						sub_sql += (sub_sql.length() > 0 ? " AND " : " WHERE ");
						sub_sql += " i.title LIKE '%' || ? || '%' ";
					} else if("nickname".equals(searchType)) {
						sub_sql += (sub_sql.length() > 0 ? " AND " : " WHERE ");
						sub_sql += " u.nickname LIKE '%' || ? || '%' ";
					} else if("both".equals(searchType)) {
						sub_sql += (sub_sql.length() > 0 ? " AND " : " WHERE ");
						sub_sql += " (i.title LIKE '%' || ? || '%' OR i.content LIKE '%' || ? || '%') ";
					}
				}
				
				
			sql = "SELECT COUNT(*) FROM inquiry i JOIN users u ON i.user_num = u.user_num " + sub_sql;
			
			pstmt = conn.prepareStatement(sql);
			
			if(status != null && !"".equals(status)) {
				pstmt.setInt(++cnt,Integer.parseInt(status));
			}
			
			if(keyword != null && !"".equals(keyword)) {
				if("title".equals(searchType) || "nickname".equals(searchType)) {
					pstmt.setString(++cnt, keyword);
				} else if("both".equals(searchType)) {
					pstmt.setString(++cnt, keyword);
					pstmt.setString(++cnt, keyword);
				}
			}
			
			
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
		
		// 사용자) 내 문의 개수
		public int getMyInquiryCount(long user_num, String status, String searchType, String keyword) throws Exception {
		    Connection conn = null;
		    PreparedStatement pstmt = null;
		    ResultSet rs = null;
		    StringBuilder sql = new StringBuilder();
		    int count = 0;
		    int cnt = 0;

		    try {
		        conn = DBUtil.getConnection();

		        sql.append("SELECT COUNT(*) FROM inquiry ");
		        sql.append("WHERE user_num = ? ");
		        sql.append("AND status <> 3 ");

		        // 답변 대기 / 답변 완료 탭 필터
		        if (status != null && !"".equals(status)) {
		            sql.append("AND status = ? ");
		        }

		        // 검색 조건
		        if (keyword != null && !"".equals(keyword)) {
		            if ("title".equals(searchType)) {
		                sql.append("AND title LIKE ? ");
		            } else if ("content".equals(searchType)) {
		                sql.append("AND content LIKE ? ");
		            } else {
		                sql.append("AND (title LIKE ? OR content LIKE ?) ");
		            }
		        }

		        pstmt = conn.prepareStatement(sql.toString());

		        pstmt.setLong(++cnt, user_num);

		        if (status != null && !"".equals(status)) {
		            pstmt.setInt(++cnt, Integer.parseInt(status));
		        }

		        if (keyword != null && !"".equals(keyword)) {
		            if ("title".equals(searchType) || "content".equals(searchType)) {
		                pstmt.setString(++cnt, "%" + keyword + "%");
		            } else {
		                pstmt.setString(++cnt, "%" + keyword + "%");
		                pstmt.setString(++cnt, "%" + keyword + "%");
		            }
		        }

		        rs = pstmt.executeQuery();

		        if (rs.next()) {
		            count = rs.getInt(1);
		        }

		    } catch (Exception e) {
		        throw new Exception(e);
		    } finally {
		        DBUtil.executeClose(rs, pstmt, conn);
		    }

		    return count;
		}

		//문의 상태 갯수 구하기
		public int getMyInquiryStatusCount(long user_num, int status) throws Exception {
		    Connection conn = null;
		    PreparedStatement pstmt = null;
		    ResultSet rs = null;
		    String sql = null;
		    int count = 0;

		    try {
		        conn = DBUtil.getConnection();

		        sql = "SELECT COUNT(*) FROM inquiry WHERE user_num=? AND status=?";

		        pstmt = conn.prepareStatement(sql);
		        pstmt.setLong(1, user_num);
		        pstmt.setInt(2, status);

		        rs = pstmt.executeQuery();

		        if(rs.next()) {
		            count = rs.getInt(1);
		        }
		    } finally {
		        DBUtil.executeClose(rs, pstmt, conn);
		    }

		    return count;
		}
		
		// 문의 삭제
		public void softDeleteInquiry(long inquiry_num, long user_num) throws Exception {
		    Connection conn = null;
		    PreparedStatement pstmt = null;

		    try {
		        conn = DBUtil.getConnection();

		        String sql = ""
		                + "UPDATE inquiry "
		                + "   SET status = 3 "
		                + " WHERE inquiry_num = ? "
		                + "   AND user_num = ? "
		                + "   AND status = 1";

		        pstmt = conn.prepareStatement(sql);
		        pstmt.setLong(1, inquiry_num);
		        pstmt.setLong(2, user_num);

		        pstmt.executeUpdate();

		    } finally {
		        DBUtil.executeClose(null, pstmt, conn);
		    }
		}
		
		//관리자 문의 조회
		public List<InquiryVO> getAdminInquiryList(int start,int end, String status, String sort, String searchType,String keyword) throws Exception{
			
			
			Connection conn = null;
			PreparedStatement pstmt = null;
			ResultSet rs = null;
			List<InquiryVO> list = null;
			String sql = null;
			String sub_sql = "";
			String order_sql ="";
			int cnt = 0;
			try {
				conn = DBUtil.getConnection();
				
				//상태 필터
				if(status != null && !"".equals(status)) {
					sub_sql += " WHERE i.status=?";
				}
				//정렬
				if(sort == null  || "".equals(sort) || "latest".equals(sort)) {
					//최신순
					order_sql = " ORDER BY i.inquiry_num DESC";
					
				}else if("oldest".equals(sort)){
					order_sql = " ORDER BY i.inquiry_num ASC";
				}
				
				if(keyword != null && !"".equals(keyword)) {
					if("title".equals(searchType)) {
						sub_sql += (sub_sql.length() > 0 ? " AND " : " WHERE ");
						sub_sql += " i.title LIKE '%' || ? || '%' ";
					} else if("nickname".equals(searchType)) {
						sub_sql += (sub_sql.length() > 0 ? " AND " : " WHERE ");
						sub_sql += " u.nickname LIKE '%' || ? || '%' ";
					} else if("both".equals(searchType)) {
						sub_sql += (sub_sql.length() > 0 ? " AND " : " WHERE ");
						sub_sql += " (i.title LIKE '%' || ? || '%' OR i.content LIKE '%' || ? || '%') ";
					}
				}
				
				
				sql = "SELECT * FROM ("
						+ " SELECT a.*, rownum rnum FROM("
						+ " SELECT i.*, u.nickname "
						+ " FROM inquiry i JOIN users u ON i.user_num = u.user_num"
						 +sub_sql + order_sql
						 + " ) a"
						 + " ) WHERE rnum >= ? AND rnum <=?";
				
				
				pstmt = conn.prepareStatement(sql);
				
				
				
				
				if(status !=null && !"".equals(status)) {
					pstmt.setInt(++cnt,Integer.parseInt(status));
				}
				
				
				if(keyword != null && !"".equals(keyword)) {
					if("title".equals(searchType) || "nickname".equals(searchType)) {
						pstmt.setString(++cnt, keyword);
					} else if("both".equals(searchType)) {
						pstmt.setString(++cnt, keyword);
						pstmt.setString(++cnt, keyword);
					}
				}
				
				pstmt.setInt(++cnt, start);
				pstmt.setInt(++cnt, end);
				
				rs = pstmt.executeQuery();
				
				list = new ArrayList<InquiryVO>();
				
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
					inquiry.setNickname(rs.getString("nickname"));
					
					list.add(inquiry);
				}
						
			}catch(Exception e) {
				throw new Exception(e);
			}finally {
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
		
		  
		//내 문의 삭제
		public void deleteInquiry(long inquiry_num) throws Exception{
			Connection conn = null;
			PreparedStatement pstmt = null;
			String sql = null;
			
			try {
				conn = DBUtil.getConnection();
				sql = "DELETE FROM inquiry WHERE inquiry_num=?";
				pstmt = conn.prepareStatement(sql);
				pstmt.setLong(1, inquiry_num);
				pstmt.executeUpdate();
			}catch(Exception e) {
				throw new Exception(e);
			}finally {
				DBUtil.executeClose(null, pstmt, conn);
			}
		}
		
		
}
