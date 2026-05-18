package kr.record.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;

import kr.record.vo.RecordVO;
import kr.util.DBUtil;

public class RecordDAO {

	private static RecordDAO instance = new RecordDAO();

	public static RecordDAO getInstance() 
	{
		return instance;
	}

	public RecordDAO()
	{

	}
	
	//개인 유저 골수 top 10
		public List<RecordVO> getGoalsTop()throws Exception
		{
			Connection conn = null;
			PreparedStatement pstmt = null;
			String sql = null;
			ResultSet rs = null;
			List<RecordVO> list = null;
			int cnt =1;

			try
			{
				conn = DBUtil.getConnection();
				sql = """
						SELECT u.user_num,
						u.nickname,
						c.name,
						NVL(SUM(mpr.goal),0) AS t_goal
						FROM users u
						LEFT JOIN match_player_records mpr
						ON u.user_num = mpr.user_num
						JOIN clubs_member cm
						ON u.user_num = cm.user_num
						JOIN clubs c
						ON cm.clubs_num = c.club_num
						GROUP BY u.user_num, u.nickname, c.name
						ORDER BY t_goal DESC, u.nickname DESC
						""";
				pstmt = conn.prepareStatement(sql);
				rs = pstmt.executeQuery();
				list = new ArrayList<RecordVO>();
				
				while(rs.next())
				{
					if(cnt == 11) break;
					RecordVO t = new RecordVO();
					t.setNickName(rs.getString("nickname"));
					t.setClubName(rs.getString("name"));
					t.setTotalGoal(rs.getInt("t_goal"));
					t.setRank(cnt++);
					list.add(t);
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
		//개인 Assist top 10
		public List<RecordVO> getAssistTop()throws Exception
		{
			Connection conn = null;
			PreparedStatement pstmt = null;
			String sql = null;
			ResultSet rs = null;
			List<RecordVO> list = null;
			int cnt =1;

			try
			{
				conn = DBUtil.getConnection();
				sql = """
						SELECT u.user_num,
						u.nickname,
						c.name,
						NVL(SUM(mpr.assist),0) AS t_assist
						FROM users u
						LEFT JOIN match_player_records mpr
						ON u.user_num = mpr.user_num
						JOIN clubs_member cm
						ON u.user_num = cm.user_num
						JOIN clubs c
						ON cm.clubs_num = c.club_num
						GROUP BY u.user_num, u.nickname, c.name
						ORDER BY t_assist DESC, u.nickname DESC
						""";
				pstmt = conn.prepareStatement(sql);
				rs = pstmt.executeQuery();
				list = new ArrayList<RecordVO>();
				
				while(rs.next())
				{
					if(cnt == 11) break;
					RecordVO t = new RecordVO();
					t.setNickName(rs.getString("nickname"));
					t.setClubName(rs.getString("name"));
					t.setAssist_score(rs.getInt("t_assist"));
					t.setRank(cnt++);
					list.add(t);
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
		
		//개인 Assist MOM 10
				public List<RecordVO> getMOMTop()throws Exception
				{
					Connection conn = null;
					PreparedStatement pstmt = null;
					String sql = null;
					ResultSet rs = null;
					List<RecordVO> list = null;
					int cnt =1;

					try
					{
						conn = DBUtil.getConnection();
						sql = """
								SELECT u.user_num,
								u.nickname,
								c.name,
								NVL(count(m.target_user_num),0) AS t_mom
								FROM users u
								LEFT JOIN mom_votes m
								ON u.user_num = m.user_num
								JOIN clubs_member cm
								ON u.user_num = cm.user_num
								JOIN clubs c
								ON cm.clubs_num = c.club_num
								GROUP BY u.user_num, u.nickname, c.name
								ORDER BY t_mom DESC, u.nickname DESC
								""";
						pstmt = conn.prepareStatement(sql);
						rs = pstmt.executeQuery();
						list = new ArrayList<RecordVO>();
						
						while(rs.next())
						{
							if(cnt == 11) break;
							RecordVO t = new RecordVO();
							t.setNickName(rs.getString("nickname"));
							t.setClubName(rs.getString("name"));
							t.setMom_score(rs.getInt("t_mom"));
							t.setRank(cnt++);
							list.add(t);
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
				
				//팀당 골수 top 10
				public List<RecordVO> getGoalsTopByTeam()throws Exception
				{
					Connection conn = null;
					PreparedStatement pstmt = null;
					String sql = null;
					ResultSet rs = null;
					List<RecordVO> list = null;
					int cnt =1;

					try
					{
						conn = DBUtil.getConnection();
						sql = """
							SELECT c.name, c.region,
							SUM(mpr.goal) AS total_goal
							FROM clubs_member cm
							JOIN match_player_records mpr
							ON cm.user_num = mpr.user_num
							Join clubs c on c.club_num = cm.clubs_num
							GROUP BY c.name, c.region 
							Order by total_goal desc, c.name desc
								""";
						pstmt = conn.prepareStatement(sql);
						rs = pstmt.executeQuery();
						list = new ArrayList<RecordVO>();
						
						while(rs.next())
						{
							if(cnt == 11) break;
							RecordVO t = new RecordVO();
							t.setClubName(rs.getString("name"));
							t.setRegion(rs.getString("region"));
							t.setTotalGoal(rs.getInt("total_goal"));
							t.setRank(cnt++);
							list.add(t);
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
				
				//팀당 Assist top 10
				public List<RecordVO> getAssitsTopByTeam()throws Exception
				{
					Connection conn = null;
					PreparedStatement pstmt = null;
					String sql = null;
					ResultSet rs = null;
					List<RecordVO> list = null;
					int cnt =1;

					try
					{
						conn = DBUtil.getConnection();
						sql = """
							SELECT c.name, c.region,
							SUM(mpr.assist) AS total_assist
							FROM clubs_member cm
							JOIN match_player_records mpr
							ON cm.user_num = mpr.user_num
							Join clubs c on c.club_num = cm.clubs_num
							GROUP BY c.name, c.region
							order by total_assist desc
								""";
						pstmt = conn.prepareStatement(sql);
						rs = pstmt.executeQuery();
						list = new ArrayList<RecordVO>();
						
						while(rs.next())
						{
							if(cnt == 11) break;
							RecordVO t = new RecordVO();
							t.setClubName(rs.getString("name"));
							t.setRegion(rs.getString("region"));
							t.setAssist_score(rs.getInt("total_assist"));
							t.setRank(cnt++);
							list.add(t);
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
				
				//팀당 MOM 득표수 구하기
				public List<RecordVO> getMOMTopteam()throws Exception
				{
					Connection conn = null;
					PreparedStatement pstmt = null;
					String sql = null;
					ResultSet rs = null;
					List<RecordVO> list = null;
					int cnt =1;

					try
					{
						conn = DBUtil.getConnection();
						sql = """
								SELECT c.name,
								c.region,
								NVL(COUNT(m.target_user_num),0) AS total_mom
								FROM clubs_member cm
								JOIN clubs c
								ON cm.clubs_num = c.club_num
								LEFT JOIN mom_votes m
								ON cm.user_num = m.target_user_num
								GROUP BY c.name, c.region
								ORDER BY total_mom DESC, c.name desc
								""";
						pstmt = conn.prepareStatement(sql);
						rs = pstmt.executeQuery();
						list = new ArrayList<RecordVO>();
						
						while(rs.next())
						{
							if(cnt == 11) break;
							RecordVO t = new RecordVO();
							t.setClubName(rs.getString("name"));
							t.setRegion(rs.getString("region"));
							t.setMom_score(rs.getInt("total_mom"));
							t.setRank(cnt++);
							list.add(t);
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
		//이번달 MOM 가져오기
				
			public String getTopMomMonth()throws Exception
			{
				Connection conn = null;
				PreparedStatement pstmt = null;
				String sql = null;
				ResultSet rs = null;
				String result = null;
				
				

				try
				{
					conn = DBUtil.getConnection();
					LocalDate today = LocalDate.now();
					DateTimeFormatter formatter = DateTimeFormatter.ofPattern("MM");

					String today_date = today.format(formatter);
					sql = """
							SELECT COUNT(m.target_user_num) AS counter,
							u.nickname
							FROM mom_votes m
							JOIN users u
							ON u.user_num = m.user_num
							GROUP BY u.nickname
							ORDER BY counter DESC;
							
							""";
					pstmt = conn.prepareStatement(sql);
					rs = pstmt.executeQuery();
					
					if(rs.next())
					{
						result = rs.getString(2);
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
				return result;
			}
				
				
}
