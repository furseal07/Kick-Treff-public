package kr.record.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;

import kr.match.vo.MatchListVO;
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
			SELECT 
				    u.user_num,
				    u.nickname,
				    CASE 
				        WHEN c.status = 3 OR c.name IS NULL 
				        THEN '무소속'
				        ELSE c.name
				    END AS club_name,
				    NVL(SUM(mpr.goal), 0) AS t_goal
				FROM users u
				LEFT JOIN match_player_records mpr
				    ON u.user_num = mpr.user_num
				LEFT JOIN clubs_member cm
				    ON u.user_num = cm.user_num
				LEFT JOIN clubs c
				    ON cm.clubs_num = c.club_num
				GROUP BY 
				    u.user_num,
				    u.nickname,
				    CASE 
				        WHEN c.status = 3 OR c.name IS NULL 
				        THEN '무소속'
				        ELSE c.name
				    END
				ORDER BY 
				    t_goal DESC,
				    u.nickname DESC
						""";
				pstmt = conn.prepareStatement(sql);
				rs = pstmt.executeQuery();
				list = new ArrayList<RecordVO>();
				
				while(rs.next())
				{
					if(cnt == 11) break;
					RecordVO t = new RecordVO();
					t.setUserNum(rs.getInt("user_num"));
					t.setNickName(rs.getString("nickname"));
					t.setClubName(rs.getString("club_name"));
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
						CASE 
						WHEN c.status = 3 OR c.name IS NULL 
						THEN '무소속'
						ELSE c.name
						END AS club_name,
						NVL(SUM(mpr.assist),0) AS t_assist
						FROM users u
						LEFT JOIN match_player_records mpr
						ON u.user_num = mpr.user_num
						JOIN clubs_member cm
						ON u.user_num = cm.user_num
						JOIN clubs c
						ON cm.clubs_num = c.club_num
						GROUP BY u.user_num, u.nickname,  CASE 
					    WHEN c.status = 3 OR c.name IS NULL 
						THEN '무소속'
						ELSE c.name
						END
						ORDER BY t_assist DESC, u.nickname DESC
						""";
				pstmt = conn.prepareStatement(sql);
				rs = pstmt.executeQuery();
				list = new ArrayList<RecordVO>();
				
				while(rs.next())
				{
					if(cnt == 11) break;
					RecordVO t = new RecordVO();
					t.setUserNum(rs.getInt("user_num"));
					t.setNickName(rs.getString("nickname"));
					t.setClubName(rs.getString("club_name"));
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
						        CASE 
						        WHEN c.status = 3 OR c.name IS NULL 
						        THEN '무소속'
						        ELSE c.name
						        END AS club_name,
						        NVL(count(m.target_user_num),0) AS t_mom
						        FROM users u
						        LEFT JOIN mom_votes m
						        ON u.user_num = m.target_user_num
						        JOIN clubs_member cm
						        ON u.user_num = cm.user_num
						        JOIN clubs c
						        ON cm.clubs_num = c.club_num
						        GROUP BY u.user_num, u.nickname, CASE 
						        WHEN c.status = 3 OR c.name IS NULL 
						        THEN '무소속'
						        ELSE c.name
						        END
						        ORDER BY t_mom DESC, u.nickname DESC
						        """;
						pstmt = conn.prepareStatement(sql);
						rs = pstmt.executeQuery();
						list = new ArrayList<RecordVO>();
						
						while(rs.next())
						{
							if(cnt == 11) break;
							RecordVO t = new RecordVO();
							t.setUserNum(rs.getInt("user_num"));
							t.setNickName(rs.getString("nickname"));
							t.setClubName(rs.getString("club_name"));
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
				
				// 개인 매너 점수 TOP 10
				public List<RecordVO> getMannerTop() throws Exception {
				    Connection conn = null;
				    PreparedStatement pstmt = null;
				    String sql = null;
				    ResultSet rs = null;
				    List<RecordVO> list = null;
				    int cnt = 1;

				    try {
				        conn = DBUtil.getConnection();

				        sql = """
				            SELECT
				                u.user_num,
				                u.nickname,
				                CASE
				                    WHEN c.status = 3 OR c.name IS NULL
				                    THEN '무소속'
				                    ELSE c.name
				                END AS club_name,
				                NVL(COUNT(mv.target_user_id), 0) AS t_manner
				            FROM users u
				            LEFT JOIN manner_votes mv
				                ON u.user_num = mv.target_user_id
				            LEFT JOIN clubs_member cm
				                ON u.user_num = cm.user_num
				               AND cm.status = 1
				            LEFT JOIN clubs c
				                ON cm.clubs_num = c.club_num
				            GROUP BY
				                u.user_num,
				                u.nickname,
				                CASE
				                    WHEN c.status = 3 OR c.name IS NULL
				                    THEN '무소속'
				                    ELSE c.name
				                END
				            ORDER BY
				                t_manner DESC,
				                u.nickname DESC
				        """;

				        pstmt = conn.prepareStatement(sql);
				        rs = pstmt.executeQuery();
				        list = new ArrayList<RecordVO>();

				        while (rs.next()) {
				            if (cnt == 11) break;

				            RecordVO t = new RecordVO();
				            t.setUserNum(rs.getInt("user_num"));
				            t.setNickName(rs.getString("nickname"));
				            t.setClubName(rs.getString("club_name"));
				            t.setManner_score(rs.getInt("t_manner"));
				            t.setRank(cnt++);

				            list.add(t);
				        }

				    } catch (Exception e) {
				        throw new Exception(e);
				    } finally {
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
							SELECT c.club_num, c.name, c.region,
						    SUM(mpr.goal) AS total_goal
						    FROM clubs_member cm
						    JOIN match_player_records mpr
						    ON cm.user_num = mpr.user_num
						    JOIN clubs c ON c.club_num = cm.clubs_num
						    WHERE c.status != 3
						    GROUP BY c.club_num, c.name, c.region
						    ORDER BY total_goal DESC, c.name DESC
								""";
						pstmt = conn.prepareStatement(sql);
						rs = pstmt.executeQuery();
						list = new ArrayList<RecordVO>();
						
						while(rs.next())
						{
							if(cnt == 11) break;
							RecordVO t = new RecordVO();
							t.setClubNum(rs.getInt("club_num"));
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
							    SELECT c.club_num, c.name, c.region,
							    SUM(mpr.assist) AS total_assist
							    FROM clubs_member cm
							    JOIN match_player_records mpr
							    ON cm.user_num = mpr.user_num
							    JOIN clubs c ON c.club_num = cm.clubs_num
							    WHERE c.status != 3
							    GROUP BY c.club_num, c.name, c.region
							    ORDER BY total_assist DESC
							        """;
						pstmt = conn.prepareStatement(sql);
						rs = pstmt.executeQuery();
						list = new ArrayList<RecordVO>();
						
						while(rs.next())
						{
							if(cnt == 11) break;
							RecordVO t = new RecordVO();
							t.setClubNum(rs.getInt("club_num"));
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
							    SELECT c.club_num,
							    c.name,
							    c.region,
							    NVL(COUNT(m.target_user_num),0) AS total_mom
							    FROM clubs_member cm
							    JOIN clubs c
							    ON cm.clubs_num = c.club_num
							    LEFT JOIN mom_votes m
							    ON cm.user_num = m.target_user_num
							    WHERE c.status != 3
							    GROUP BY c.club_num, c.name, c.region
							    ORDER BY total_mom DESC, c.name DESC
							        """;
						pstmt = conn.prepareStatement(sql);
						rs = pstmt.executeQuery();
						list = new ArrayList<RecordVO>();
						
						while(rs.next())
						{
							if(cnt == 11) break;
							RecordVO t = new RecordVO();
							t.setClubNum(rs.getInt("club_num"));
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
				
			//최신으로 완료된 경기 가져오기
			public List<MatchListVO> getLatestMatches()throws Exception
			{
				Connection conn = null;
				PreparedStatement pstmt = null;
				String sql = null;
				ResultSet rs = null;
				List<MatchListVO> list = null;
				int counter = 0;
				
				try
				{
					conn = DBUtil.getConnection();
					sql = """
							SELECT
							m.match_num,
							sr.res_date,
							sr.res_time,
							m.status,
							m.tier,
							s.name,

						
						    hc.club_num AS home_club_num,
						    hc.name AS home_team_name,
						    hc.photo AS home_team_photo,

						    
						    ac.club_num AS away_club_num,
						    ac.name AS away_team_name,
						    ac.photo AS away_team_photo,
						
						    
						    NVL(mr.home_score, 0) AS home_score,
						    NVL(mr.away_score, 0) AS away_score

							FROM matches m
							
							JOIN stadium_reservations sr
							    ON m.res_num = sr.res_num
							
							JOIN clubs hc
							    ON m.home_num = hc.club_num
							
							JOIN clubs ac
							    ON m.away_num = ac.club_num
							    
							JOIN stadiums s
								on sr.stadium_num = s.stadium_num
							
							LEFT JOIN match_results mr
							    ON m.match_num = mr.match_num
							
							WHERE m.away_num IS NOT NULL
							and m.status in (3)
							and hc.status != 3
							and ac.status != 3
							
							ORDER BY sr.res_date, sr.res_time
							""";
							pstmt = conn.prepareStatement(sql);
							rs = pstmt.executeQuery();
							list = new ArrayList<>();
							
							while(rs.next() && counter != 5)
							{
								MatchListVO match = new MatchListVO();
								match.setMatch_num(rs.getLong("match_num"));
								match.setRes_date(rs.getDate("res_date"));
								match.setRes_time(rs.getString("res_time"));
								match.setHome_name(rs.getString("home_team_name"));
								match.setAway_name(rs.getString("away_team_name"));
								match.setStadiumName(rs.getString("name"));
								match.setHome_photo(rs.getString("home_team_photo"));
								match.setAway_photo(rs.getString("away_team_photo"));
								match.setHome_score(rs.getInt("home_score"));
								match.setAway_score(rs.getInt("away_score"));
								list.add(match);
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
			 
				
}
