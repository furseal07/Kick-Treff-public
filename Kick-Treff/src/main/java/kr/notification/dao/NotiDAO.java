package kr.notification.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.notification.vo.NotiVO;
import kr.util.DBUtil;

public class NotiDAO {
	
	
	//Singleton 패턴
	private static NotiDAO instance = new NotiDAO();
	
	public static NotiDAO getInstance()
	{
		return instance;
	}
	
	public NotiDAO() {};
	
	
	//해당 유저에게 해당하는 전체 알림 가져오기
	
	public int getAllNoti(long user_num)throws Exception
	{
		
		int total = 0;
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		String sql = null;
		System.out.println(user_num);
		try
		{
			conn = DBUtil.getConnection();
			sql = "select count(*) from notification where user_num = ?";
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, user_num);
			rs = pstmt.executeQuery();
			
			if(rs.next())
			{
				total = rs.getInt(1);
			}
			
		}
		catch(Exception e)
		{
			throw new Exception(e);
		}
		finally
		{
			DBUtil.executeClose(rs, pstmt, conn);
		}
		
		
		return total;
	}
	
	//필터링된 알림 가져오기
	
	
	//command1 = unread, command2 = noti_type
	public List<NotiVO> getFilteredNotiCount(long user_num, int choice, int command2) throws Exception
	{
		List<NotiVO> list = null;
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		String sql = null;
		String sub_sql = "";
		String sub_sql2 = "";
		
		try
		{
			conn = DBUtil.getConnection();
			if(choice == 1)
			{
				sub_sql += " and is_read = 1";
			}
			else if (choice == 0)
			{
				sub_sql += " and is_read = 0";
			}
			
			if(command2 != 0)
			{
				if (command2 == 1) //클럽알림
				{
					sub_sql2 += " and notification_type = 1";
				} 
				else if (command2 == 2) //매치알림
				{
					sub_sql2 += " and notification_type = 2";
				}
				else if (command2 == 3) //공지알림
				{
					sub_sql2 += " and notification_type = 3";
				}
				else if (command2 == 4) // 포인트알림
				{
					sub_sql2 += " and notification_type = 4";
				}
				else if (command2 == 5) //채팅알림
				{
					sub_sql2 += " and notification_type = 5";
				}
			}
			
			sql = "select * from notification where user_num = ?" + sub_sql + sub_sql2 + "order by created_at";
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, user_num);
			
			rs = pstmt.executeQuery();
			list = new ArrayList<NotiVO>();
			
			while(rs.next())
			{
				NotiVO targ = new NotiVO();
				targ.setNotification_num(rs.getLong("notification_num"));
				targ.setUser_num(rs.getLong("user_num"));
				targ.setTitle(rs.getString("title"));
				targ.setContent(rs.getString("content"));
				targ.setNotification_type(rs.getInt("notification_type"));
				targ.setIs_read(rs.getInt("is_read"));
				targ.setCreated_at(rs.getTimestamp("created_at"));
				list.add(targ);
			}
			
			
		}
		catch(Exception e)
		{
			throw new Exception(e);
		}
		finally
		{
			DBUtil.executeClose(rs, pstmt, conn);
		}
		
		return list;
	}
	
	public void readAll (long user_num) throws Exception
	{
		Connection conn = null;
		PreparedStatement pstmt = null;
		String sql = null;
		
		try
		{
			conn = DBUtil.getConnection();
			sql = "update notification set is_read = 1 where is_read = 0 and user_num =?";
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, user_num);
			pstmt.executeUpdate();
		}
		catch(Exception e)
		{
			throw new Exception(e);
		}
		finally
		{
			DBUtil.executeClose(null, pstmt, conn);
		}
		
	}
	
	//최근 알림
	public List<NotiVO> getRecentNoti (long user_num)throws Exception
	{
		List<NotiVO> list = new ArrayList<>();
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		String sql = null;
		int counter = 0;
		
		try
		{
			conn = DBUtil.getConnection();
			sql = """
					select * from notification where user_num = ?
					order by created_at desc
					
					
					""";
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, user_num);
			rs =pstmt.executeQuery();
			while(rs.next())
			{
				if(counter == 5)
				{
					break;
				}
				NotiVO vo = new NotiVO();
				vo.setNotification_num(rs.getLong("notification_num"));
				vo.setTitle(rs.getString("title"));
				vo.setContent(rs.getString("content"));
				vo.setNotification_type(rs.getInt("notification_type"));
				vo.setIs_read(rs.getInt("is_read"));
				vo.setCreated_at(rs.getTimestamp("created_at"));
				vo.setLink_url(rs.getString("link_url"));   // ← 추가
				list.add(vo);
				counter++;
			}
			
			
		}
		catch(Exception e)
		{
			throw new Exception(e);
		}
		finally
		{
			DBUtil.executeClose(rs, pstmt, conn);
		}
		return list;
	}
	
	public void markRead(long noti_num, Long user_num) {
	    String sql = null;
	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    try {
	        conn = DBUtil.getConnection();
	        sql = " UPDATE notification SET is_read = 1 WHERE notification_num = ? AND user_num = ?";
	        pstmt = conn.prepareStatement(sql);
	        pstmt.setLong(1, noti_num);
	        pstmt.setLong(2, user_num);
	        pstmt.executeUpdate();
	    } catch (Exception e) {
	        e.printStackTrace();
	    } finally {
	        DBUtil.executeClose(null, pstmt, conn);
	    }
	
}
}
