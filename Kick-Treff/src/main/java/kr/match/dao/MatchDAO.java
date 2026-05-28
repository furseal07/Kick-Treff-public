package kr.match.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.sql.Date;
import java.util.List;

import kr.match.vo.MatchApplicationVO;
import kr.match.vo.MatchAttendanceVO;
import kr.match.vo.MatchDetailVO;
import kr.match.vo.MatchListVO;
import kr.match.vo.MatchPlayerRecordVO;
import kr.match.vo.MatchesVO;
import kr.match.vo.Stadium_ReservationVO;
import kr.util.DBUtil;

public class MatchDAO {
	private static MatchDAO instance = new MatchDAO();
	
	public static MatchDAO getInstance() {
		return instance;
	}

	private MatchDAO() {}
	
	//매치 예약 + 개설(구장,날짜 선택)
	public void insertReservationAndMatch(
	        long stadium_num, long user_num, String res_date, String res_time,
	        MatchesVO match) throws Exception {   

	    Connection conn = null;
	    PreparedStatement pstmt1 = null;
	    PreparedStatement pstmt2 = null;
	    PreparedStatement pstmt3 = null;				
	    PreparedStatement pstmt4 = null;
	    PreparedStatement pstmt5 = null;
	    PreparedStatement pstmt6 = null;
	    ResultSet rs = null;
	    String sql = null;

	    try {
	        conn = DBUtil.getConnection();
	        conn.setAutoCommit(false);

	      
	        pstmt1 = conn.prepareStatement(
	            "SELECT user_num FROM stadiums WHERE stadium_num = ?"
	        );
	        pstmt1.setLong(1, stadium_num);
	        rs = pstmt1.executeQuery();
	        long ref_num = 0;
	        if (rs.next()) {
	            ref_num = rs.getLong("user_num");  // 구장 담당 심판
	        }
	        

	        
	        pstmt2 = conn.prepareStatement("""
	                INSERT INTO stadium_reservations
	                    (res_num, stadium_num, user_num, res_date, res_time, ref_num)
	                VALUES
	                    (stadium_reservations_seq.NEXTVAL, ?, ?, TO_DATE(?, 'YYYY-MM-DD'), ?, ?)
	                """);
	        pstmt2.setLong(1, stadium_num);
	        pstmt2.setLong(2, user_num);
	        pstmt2.setString(3, res_date);
	        pstmt2.setString(4, res_time);
	        pstmt2.setLong(5, ref_num);
	        pstmt2.executeUpdate();
	       

	        
	        pstmt3 = conn.prepareStatement(
	            "SELECT stadium_reservations_seq.CURRVAL AS res_num FROM DUAL"
	        );
	        rs = pstmt3.executeQuery();
	        long res_num = 0;
	        if (rs.next()) {
	            res_num = rs.getLong("res_num");
	        }
	        
	        
	        pstmt4 = conn.prepareStatement("""
	                INSERT INTO matches
	                    (match_num, user_num, res_num, status,
	                     home_num, pnum, match_title, tier, ref_num)
	                VALUES
	                    (matches_seq.NEXTVAL, ?, ?, 1, ?, ?, ?, ?, ?)
	                """);
	        pstmt4.setLong(1, match.getUser_num());
	        pstmt4.setLong(2, res_num);
	        pstmt4.setLong(3, match.getHome_num());
	        pstmt4.setInt(4, match.getPnum());
	        pstmt4.setString(5, match.getMatch_title());
	        pstmt4.setInt(6, match.getTier());
	        pstmt4.setLong(7, ref_num);   // ← 구장에서 가져온 심판 번호
	        pstmt4.executeUpdate();
	       
	        
	        sql = "select matches_seq.currval as match_num from dual";
	        pstmt5 = conn.prepareStatement(sql);
	        rs = pstmt5.executeQuery();
	        
	        long match_num = 0;
	        
	        if(rs.next()) {
	        	match_num = rs.getLong(1);
	        }
	        
	        sql = """
	        		insert into match_attendance (roster_num,match_num,club_num,user_num)
	        		select match_attendance_seq.nextval,?,clubs_num,user_num from clubs_member where clubs_num = ?
	        		""";
	        pstmt6 = conn.prepareStatement(sql);
	        pstmt6.setLong(1, match_num);
	        pstmt6.setLong(2,match.getHome_num());
	        pstmt6.executeUpdate();
	        
	        insertNotificationToClubMembers(match.getHome_num(), "매치 참여 여부를 선택해주세요.", "새 매치가 개설되었습니다. 내 경기 목록에서 참여 여부를 선택해주세요.");
	        		
	        conn.commit();

	    } catch (Exception e) {
	        conn.rollback();
	        throw new Exception(e);
	    } finally {
	    	DBUtil.executeClose(null, pstmt6, null);
	    	DBUtil.executeClose(null, pstmt5, null);
	    	DBUtil.executeClose(null, pstmt4, null);
	    	DBUtil.executeClose(null, pstmt3, null);
	    	DBUtil.executeClose(null, pstmt2, null);
	    	DBUtil.executeClose(rs, pstmt1, conn);
	    }
	}
	
	
	
	//매치 총레코드수(검색 레코드 수)
	public int getMatchCount(String sType,String status,String region,String resDate,String tier) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		String sql = null;
		String sub_sql = " where 1=1 ";
		int count = 0;
		int cnt = 0;
		
		try {
			conn = DBUtil.getConnection();
			
			if (sType != null && !"".equals(sType.trim())) {
	            sub_sql += " AND s.s_type = ? ";
	        }
	        if (region != null && !"".equals(region.trim())) {
	            sub_sql += " AND s.address LIKE '%' || ? || '%' ";
	        }
	        if (resDate != null && !"".equals(resDate.trim())) {
	        	if (resDate.equals("1")) {
					sub_sql += " AND TO_CHAR(r.res_date, 'YYYY-MM-DD') = TO_CHAR(SYSDATE, 'YYYY-MM-DD') ";
				} else if (resDate.equals("2")) {
					sub_sql += " AND r.res_date BETWEEN TRUNC(SYSDATE, 'IW') AND TRUNC(SYSDATE, 'IW') + 7 ";
				} else if (resDate.equals("3")) {
					sub_sql += " AND TO_CHAR(r.res_date, 'YYYY-MM') = TO_CHAR(SYSDATE, 'YYYY-MM') ";
				}
	        }
	        if (tier != null && !"".equals(tier.trim())) {
	            sub_sql += " AND m.tier = ? ";
	        }
	        if(status != null && !"".equals(status.trim())) {
	        	sub_sql += " and m.status = ? ";
	        }
	        
	        sql = """
	        		select count(*)
	        		from matches m
	        		join stadium_reservations r using(res_num)
	        		join stadiums s using(stadium_num)
	        		""" + sub_sql;
	        
	        pstmt = conn.prepareStatement(sql);
	        
	        if (sType != null && !"".equals(sType.trim())) {
	            pstmt.setInt(++cnt, Integer.parseInt(sType));
	        }
	        if (region != null && !"".equals(region.trim())) {
	            pstmt.setString(++cnt, region);
	        }
	        if (tier != null && !"".equals(tier.trim())) {
	            pstmt.setInt(++cnt, Integer.parseInt(tier));
	        }
	        if(status != null && !"".equals(status.trim())) {
	        	pstmt.setInt(++cnt,Integer.parseInt(status));
	        }
	        
	        rs = pstmt.executeQuery();
	        if (rs.next()) {
	            count = rs.getInt(1); 
	        }
	        
	        
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(rs, pstmt, conn);
		}
		return count;
	}
	
	// 매치 조회(검색/필터)
	// myClubNum: 현재 로그인 사용자의 소속 클럽 번호. 비로그인/무소속이면 0.
	public List<MatchListVO> getListMatch(int start, int end,
	                                      String sType, String status,
	                                      String region, String resDate,
	                                      String tier, long myClubNum) throws Exception {
	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;
	    List<MatchListVO> list = null;
	    String sql = null;
	    String sub_sql = " WHERE 1=1 ";
	    int cnt = 0;

	    try {
	        conn = DBUtil.getConnection();

	        if (sType != null && !"".equals(sType.trim())) {
	            sub_sql += " AND s.s_type = ? ";
	        }

	        if (region != null && !"".equals(region.trim())) {
	            sub_sql += " AND s.address LIKE '%' || ? || '%' ";
	        }

	        if (resDate != null && !"".equals(resDate.trim())) {
	            if (resDate.equals("1")) {
	                sub_sql += " AND TO_CHAR(r.res_date, 'YYYY-MM-DD') = TO_CHAR(SYSDATE, 'YYYY-MM-DD') ";
	            } else if (resDate.equals("2")) {
	                sub_sql += " AND r.res_date BETWEEN TRUNC(SYSDATE, 'IW') AND TRUNC(SYSDATE, 'IW') + 7 ";
	            } else if (resDate.equals("3")) {
	                sub_sql += " AND TO_CHAR(r.res_date, 'YYYY-MM') = TO_CHAR(SYSDATE, 'YYYY-MM') ";
	            }
	        }

	        if (tier != null && !"".equals(tier.trim())) {
	            sub_sql += " AND m.tier = ? ";
	        }

	        if (status != null && !"".equals(status.trim())) {
	            sub_sql += " AND m.status = ? ";
	        }

	        sql = """
	                SELECT
	                    m.match_num,
	                    m.match_title,
	                    m.status,
	                    m.tier,
	                    m.pnum,
	                    r.res_date,
	                    r.res_time,
	                    s.name AS stadium_name,
	                    s.s_type,
	                    s.address,
	                    ch.name AS home_name,
	                    ch.photo AS home_photo,
	                    ch.club_num AS home_num,
	                    ca.name AS away_name,
	                    ca.photo AS away_photo,
	                    ca.club_num AS away_num,

	                    /*
	                     * 현재 로그인한 내 팀이 이 매치에 이미 신청했는지 조회
	                     * 0 = 신청 없음
	                     * 1 = 신청중
	                     * 2 = 승인됨
	                     *
	                     * 거절/취소는 재신청 가능하게 보기 위해 제외한다.
	                     */
	                    (
	                        SELECT NVL(MAX(ma.status), 0)
	                        FROM match_applications ma
	                        WHERE ma.match_num = m.match_num
	                          AND ma.club_num = ?
	                          AND ma.status IN (1, 2)
	                    ) AS my_application_status

	                FROM matches m
	                JOIN stadium_reservations r USING(res_num)
	                JOIN stadiums s USING(stadium_num)
	                JOIN clubs ch ON m.home_num = ch.club_num
	                LEFT JOIN clubs ca ON m.away_num = ca.club_num
	                """
	                + sub_sql +
	                """
	                ORDER BY m.match_num DESC
	                OFFSET ? ROWS FETCH NEXT ? ROWS ONLY
	                """;

	        pstmt = conn.prepareStatement(sql);

	        /*
	         * SELECT 절의 서브쿼리 파라미터가 제일 먼저 들어간다.
	         * 비로그인/무소속이면 0이 들어가고, 결과는 항상 0으로 나온다.
	         */
	        pstmt.setLong(++cnt, myClubNum);

	        if (sType != null && !"".equals(sType.trim())) {
	            pstmt.setInt(++cnt, Integer.parseInt(sType));
	        }

	        if (region != null && !"".equals(region.trim())) {
	            pstmt.setString(++cnt, region.trim());
	        }

	        if (tier != null && !"".equals(tier.trim())) {
	            pstmt.setInt(++cnt, Integer.parseInt(tier));
	        }

	        if (status != null && !"".equals(status.trim())) {
	            pstmt.setInt(++cnt, Integer.parseInt(status));
	        }

	        pstmt.setInt(++cnt, start - 1);
	        pstmt.setInt(++cnt, end - start + 1);

	        rs = pstmt.executeQuery();
	        list = new ArrayList<MatchListVO>();

	        while (rs.next()) {
	            MatchListVO match = new MatchListVO();

	            match.setMatch_num(rs.getLong("match_num"));
	            match.setMatch_title(rs.getString("match_title"));
	            match.setStatus(rs.getInt("status"));
	            match.setTier(rs.getInt("tier"));
	            match.setPnum(rs.getInt("pnum"));

	            match.setRes_date(rs.getDate("res_date"));
	            match.setRes_time(rs.getString("res_time"));

	            match.setHome_num(rs.getLong("home_num"));
	            match.setHome_name(rs.getString("home_name"));
	            match.setHome_photo(rs.getString("home_photo"));

	            match.setAway_num(rs.getLong("away_num"));
	            match.setAway_name(rs.getString("away_name"));
	            match.setAway_photo(rs.getString("away_photo"));

	            match.setStadiumName(rs.getString("stadium_name"));
	            match.setS_type(rs.getInt("s_type"));
	            match.setAddress(rs.getString("address"));

	            match.setMy_application_status(rs.getInt("my_application_status"));

	            list.add(match);
	        }

	    } catch (Exception e) {
	        throw new Exception(e);
	    } finally {
	        DBUtil.executeClose(rs, pstmt, conn);
	    }

	    return list;
	}
	
	//매치 상세
	public MatchDetailVO getMatchDetail(long match_num) throws Exception{
		Connection conn = null;
		PreparedStatement  pstmt = null;
		ResultSet rs = null;
		String sql = null;
		MatchDetailVO detail = null;
		
		try {
			conn = DBUtil.getConnection();
			
			sql = """
					select
					m.match_num,m.match_title,m.status,m.tier,m.pnum,m.user_num,
					m.home_num, m.away_num,
					r.res_date, r.res_time,
					s.name as stadium_name,
					s.address,s.phone as stadium_phone,
					 s.fee     AS stadium_fee, s.s_type,
                    ch.name   AS home_name,  ch.photo AS home_photo,
                    ca.name   AS away_name,  ca.photo AS away_photo,
                    u.nickname  AS host_nickname,
                    ru.nickname AS ref_nickname,
                    mr.home_score, mr.away_score,
                    wc.name   AS win_name
                FROM matches m
                JOIN stadium_reservations r ON m.res_num     = r.res_num
                JOIN stadiums s             ON r.stadium_num = s.stadium_num
                JOIN clubs ch               ON m.home_num    = ch.club_num
                LEFT JOIN clubs ca          ON m.away_num    = ca.club_num
                JOIN users u                ON m.user_num    = u.user_num
                LEFT JOIN users ru          ON m.ref_num     = ru.user_num
                LEFT JOIN match_results mr  ON m.match_num   = mr.match_num
                LEFT JOIN clubs wc          ON mr.win_club   = wc.club_num
                WHERE m.match_num = ?
					""";
			
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, match_num);
			rs = pstmt.executeQuery();
			
			if(rs.next()) {
				detail = new MatchDetailVO();
	            detail.setMatch_num(rs.getLong("match_num"));
	            detail.setUser_num(rs.getLong("user_num"));
	            detail.setMatch_title(rs.getString("match_title"));
	            detail.setStatus(rs.getInt("status"));
	            detail.setTier(rs.getInt("tier"));
	            detail.setPnum(rs.getInt("pnum"));
	            detail.setHome_num(rs.getLong("home_num"));
	            detail.setAway_num(rs.getLong("away_num"));
	            detail.setRes_date(rs.getDate("res_date"));
	            detail.setRes_time(rs.getString("res_time"));
	            detail.setStadium_name(rs.getString("stadium_name"));
	            detail.setAddress(rs.getString("address"));
	            detail.setStadium_phone(rs.getString("stadium_phone"));
	            detail.setStadium_fee(rs.getInt("stadium_fee"));
	            detail.setS_type(rs.getInt("s_type"));
	            detail.setHome_name(rs.getString("home_name"));
	            detail.setHome_photo(rs.getString("home_photo"));
	            detail.setAway_name(rs.getString("away_name"));
	            detail.setAway_photo(rs.getString("away_photo"));
	            detail.setHost_nickname(rs.getString("host_nickname"));
	            detail.setRef_nickname(rs.getString("ref_nickname"));
	            
	            if (rs.getObject("home_score") != null) {
	                detail.setHome_score(rs.getInt("home_score"));
	                detail.setAway_score(rs.getInt("away_score"));
	                detail.setWin_name(rs.getString("win_name"));
	            }
			}
			
			
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(rs, pstmt, conn);
		}
		return detail;
	}
	
	//매치 참가 인원 조회
	public List<MatchAttendanceVO> getAttendanceList(long match_num,long club_num) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		String sql = null;
		List<MatchAttendanceVO> list = null;
		
		try {
			conn = DBUtil.getConnection();
			
			sql ="""
					SELECT
					   a.roster_num, a.club_num, a.user_num, a.status,
					   u.nickname,   u.profile_image
					   FROM match_attendance a
					   JOIN users u ON a.user_num = u.user_num
					   WHERE a.match_num = ?
					   and a.club_num = ?
					   AND a.status = 2
					""";
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, match_num);
			pstmt.setLong(2, club_num);
			rs = pstmt.executeQuery();
			
			list = new ArrayList<MatchAttendanceVO>();
			
			while(rs.next()) {
				MatchAttendanceVO vo = new MatchAttendanceVO();
				vo.setRoster_num(rs.getLong("roster_num"));
	            vo.setClub_num(rs.getLong("club_num"));
	            vo.setUser_num(rs.getLong("user_num"));
	            vo.setStatus(rs.getInt("status"));
	            vo.setNickname(rs.getString("nickname"));
	            vo.setProfile_image(rs.getString("profile_image"));
	            list.add(vo);
			}
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(rs, pstmt, conn);
		}
		return list;
	}
	
	//매치 수정
	public void updateMatch(MatchesVO match,long stadium_num,String res_date,String res_time) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		PreparedStatement pstmt2 = null;
		PreparedStatement pstmt3 = null;
		ResultSet rs = null;
		String sql = null;
		
		try {
			conn = DBUtil.getConnection();
			
			conn.setAutoCommit(false);
			
			sql = """
					select res_num from matches where match_num = ?
					""";
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, match.getMatch_num());
			rs=pstmt.executeQuery();
			long res_num = 0;
			
			
			if(rs.next()) {
				res_num = rs.getLong(1);
			}
			
			pstmt2 = conn.prepareStatement("""
	                UPDATE stadium_reservations
	                SET stadium_num = ?,
	                    res_date = TO_DATE(?, 'YYYY-MM-DD'),
	                    res_time = ?
	                WHERE res_num = ?
	                """);
			
	        pstmt2.setLong(1, stadium_num);
	        pstmt2.setString(2, res_date);
	        pstmt2.setString(3, res_time);
	        pstmt2.setLong(4, res_num);
	        pstmt2.executeUpdate();
	        
	        pstmt3 = conn.prepareStatement("""
	                UPDATE matches
	                SET match_title = ?,
	                    pnum = ?,
	                    tier = ?
	                WHERE match_num = ?
	                AND status = 1
	                """);
	        
	        pstmt3.setString(1, match.getMatch_title());
	        pstmt3.setInt(2, match.getPnum());
	        pstmt3.setInt(3, match.getTier());
	        pstmt3.setLong(4, match.getMatch_num());
	        pstmt3.executeUpdate();
			
			
			conn.commit();
		}catch(Exception e) {
			conn.rollback();
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(null, pstmt3, null);
			DBUtil.executeClose(null, pstmt2, null);
			DBUtil.executeClose(rs, pstmt, conn);
		}
		
	}
	
	//매치 취소
	public void deleteMatch(long match_num) throws Exception{
		Connection conn  = null;
		PreparedStatement pstmt = null;
		PreparedStatement pstmt2 = null;
		PreparedStatement pstmt3 = null;
		PreparedStatement pstmt4 = null;
		ResultSet rs = null;
		String sql = null;
		
		try {
			conn = DBUtil.getConnection();
			conn.setAutoCommit(false);
			
			sql = """
					select res_num from matches where match_num = ?
					""";
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, match_num);
			rs= pstmt.executeQuery();
			long res_num = 0;
			
			if(rs.next()) {
				res_num = rs.getLong(1);
			}
			
			sql = """
					update matches set status = 4 where match_num =? 
					""";
			pstmt3 = conn.prepareStatement(sql);
			pstmt3.setLong(1, match_num);
			pstmt3.executeUpdate();
			
			
			
			sql = """
					update stadium_reservations set status = 2 where res_num = ?
					""";
			
			pstmt4 = conn.prepareStatement(sql);
			pstmt4.setLong(1, res_num);
			pstmt4.executeUpdate();
			
			insertNotificationToMatchParticipants(match_num, "매치가 취소되었습니다..", "참가 예정이던 매치가 취소되었습니다.");
			
			conn.commit();
		}catch(Exception e) {
			conn.rollback();
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(null, pstmt4, null);
			DBUtil.executeClose(null, pstmt3, null);
			DBUtil.executeClose(null, pstmt2, null);
			DBUtil.executeClose(rs, pstmt, conn);
		}
	}
	
	
	//매치 참가 승인/거절 
	public void updateAttendanceStatus(long match_num, long user_num, int status) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		String sql = null;
		
		try {
			conn = DBUtil.getConnection();
			
			sql = """
					update match_attendance set status =? where match_num = ? and user_num = ?
					""";
			
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, status);
			pstmt.setLong(2, match_num);
			pstmt.setLong(3, user_num);
			
			pstmt.executeUpdate();
			
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(null, pstmt, conn);
		}
	}
	
	
	//클럽 매치 조회
	public List<MatchListVO> getClubMatchList(long club_num,long user_num) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		List<MatchListVO> list = null;
		String sql = null;
		
		try {
			conn = DBUtil.getConnection();
			
			sql = """
					select m.match_num, m.match_title, m.status, m.tier,m.pnum, r.res_date, r.res_time,
					s.name as stadium_name, s.address,
					ch.club_num as home_num, ch.name as home_name, ch.photo as home_photo,
					ca.club_num AS away_num, ca.name AS away_name, ca.photo AS away_photo,
					a.status as my_attendance_status
					from matches m
					join stadium_reservations r on m.res_num = r.res_num
					join stadiums s on r.stadium_num = s.stadium_num
					join clubs ch on m.home_num = ch.club_num
					left join clubs ca on m.away_num = ca.club_num
					left join match_attendance a on a.match_num = m.match_num
					and a.club_num = ?
					and a.user_num = ?
					where (m.home_num = ? or m.away_num = ?)
					and m.status in (1,2)
					order by r.res_date asc, r.res_time asc
					""";
			
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1,club_num);
			pstmt.setLong(2, user_num);
			pstmt.setLong(3, club_num);
			pstmt.setLong(4, club_num);
			
			rs = pstmt.executeQuery();
			list = new ArrayList<MatchListVO>();
			
			while (rs.next()) {
	            MatchListVO vo = new MatchListVO();
	            vo.setPnum(rs.getInt("pnum"));
	            vo.setMatch_num(rs.getLong("match_num"));
	            vo.setMatch_title(rs.getString("match_title"));
	            vo.setStatus(rs.getInt("status"));
	            vo.setTier(rs.getInt("tier"));
	            vo.setRes_date(rs.getDate("res_date"));
	            vo.setRes_time(rs.getString("res_time"));
	            vo.setStadiumName(rs.getString("stadium_name"));
	            vo.setAddress(rs.getString("address"));

	            vo.setHome_num(rs.getLong("home_num"));
	            vo.setHome_name(rs.getString("home_name"));
	            vo.setHome_photo(rs.getString("home_photo"));

	            vo.setAway_num(rs.getLong("away_num"));
	            vo.setAway_name(rs.getString("away_name"));
	            vo.setAway_photo(rs.getString("away_photo"));

	            vo.setMy_attendance_status(rs.getInt("my_attendance_status"));

	            list.add(vo);
	        }
			
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(rs, pstmt, conn);
		}
		return list;
	}
	
	//매치 참가 인원 수 조회
	public int getAttendanceCount (long match_num , long club_num) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		String sql = null;
		int count = 0;
		
		try {
			conn = DBUtil.getConnection();
			
			sql = "select count(*) from match_attendance where match_num = ? and club_num = ? and status = 2";
			
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, match_num);
			pstmt.setLong(2, club_num);
			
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
	
	//매치 참가인원 꽉찼는지 확인
	public boolean isMatchFUll(long match_num,long club_num) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		String sql = null;
		boolean result = false;
		
		try {
			conn = DBUtil.getConnection();
			
			sql = """
					select m.pnum,(
									select count(*) from match_attendance a where a.match_num = m.match_num
									and club_num = ?
									and a.status = 2) as attendance_count
					from matches m where m.match_num = ?
					""";
			
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, club_num);
			pstmt.setLong(2, match_num);
			
			rs = pstmt.executeQuery();
			
			if(rs.next()) {
				int pnum = rs.getInt("pnum");
				int attendance_count = rs.getInt("attendance_count");
				
				result = attendance_count >= pnum;
			}
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(rs, pstmt, conn);
		}
		return result;
	}
	
	//내가 만든 매치에 들어온 신청 목록
	public List<MatchApplicationVO> getMatchApplications (long home_club_num) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		List<MatchApplicationVO> list = null;
		String sql = null;
		
		try {
			conn = DBUtil.getConnection();
			
			sql = """
					select ma.apply_num, ma.match_num, ma.club_num, ma.status, ma.applied_at, ma.processed_at,
					m.match_title, m.status as match_status, r.res_date, r.res_time,
					s.name as stadium_name,
					c.name as applicant_club_name, c.photo as applicant_club_photo
					from match_applications ma
					join matches m on ma.match_num = m.match_num
					join stadium_reservations r on m.res_num = r.res_num
					join stadiums s on r.stadium_num = s.stadium_num
					join clubs c on ma.club_num = c.club_num
					
					where m.home_num = ?
					and m.status != 4
					and ma.status in (1,2)
					order by ma.applied_at desc
					""";
			
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, home_club_num);
			
			rs = pstmt.executeQuery();
			list = new ArrayList<MatchApplicationVO>();
			
			while(rs.next()) {
				MatchApplicationVO vo = new MatchApplicationVO();

	            vo.setApply_num(rs.getLong("apply_num"));
	            vo.setMatch_num(rs.getLong("match_num"));
	            vo.setClub_num(rs.getLong("club_num"));
	            vo.setStatus(rs.getInt("status"));
	            vo.setApplied_at(rs.getDate("applied_at"));
	            vo.setProcessed_at(rs.getDate("processed_at"));

	            vo.setMatch_title(rs.getString("match_title"));
	            vo.setMatch_status(rs.getInt("match_status"));

	            vo.setRes_date(rs.getDate("res_date"));
	            vo.setRes_time(rs.getString("res_time"));

	            vo.setStadium_name(rs.getString("stadium_name"));

	            vo.setApplicant_club_name(rs.getString("applicant_club_name"));
	            vo.setApplicant_club_photo(rs.getString("applicant_club_photo"));

	            list.add(vo);
			}
			
					
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(rs, pstmt, conn);
		}
		return list;
	}
	
	
	//매치 신청 승인 
	public void updateMatchApplication(long apply_num, int status) throws Exception {
		Connection conn = null;
		PreparedStatement pstmt = null;
		PreparedStatement pstmt2 = null;
		PreparedStatement pstmt3 = null;
		PreparedStatement pstmt4 = null;
		PreparedStatement pstmt5 = null;
		PreparedStatement pstmt6 = null;
		ResultSet rs = null;
		String sql = null;
		
		try {
			conn = DBUtil.getConnection();
			conn.setAutoCommit(false);
			sql = """
					select match_num,club_num,status from match_applications where apply_num = ?
					""";
			
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, apply_num);
			rs = pstmt.executeQuery();
			
			long match_num = 0;
	        long club_num = 0;
	        int appStatus = 0;
	        
			if(rs.next()) {
				match_num = rs.getLong("match_num");
				club_num = rs.getLong("club_num");
				appStatus = rs.getInt("status");
			}
			
			if(status == 3) {
				sql = """
						update match_applications set status = 3, processed_at = sysdate where apply_num = ? and status = 1
						""";
				pstmt2 = conn.prepareStatement(sql);
				pstmt2.setLong(1, apply_num);
				pstmt2.executeUpdate();
				conn.commit();
				return;
			}
			
			sql = """
					update matches set away_num = ?, status = 2 where match_num = ? and status = 1 and away_num is null
					""";
			pstmt3 = conn.prepareStatement(sql);
			pstmt3.setLong(1, club_num);
			pstmt3.setLong(2, match_num);
			pstmt3.executeUpdate();
			
			sql = """
					update match_applications set status = 2, processed_at = sysdate where match_num = ? and apply_num = ? and status = 1 
					""";
			
			pstmt4 = conn.prepareStatement(sql);
			pstmt4.setLong(1, match_num);
			pstmt4.setLong(2, apply_num);
			pstmt4.executeUpdate();
			
			sql = """
				    update match_applications 
				    set status = 3, processed_at = sysdate 
				    where match_num = ? 
				      and apply_num != ? 
				      and status = 1
				    """;
			pstmt5 = conn.prepareStatement(sql);
			pstmt5.setLong(1, match_num);
			pstmt5.setLong(2, apply_num);
			pstmt5.executeUpdate();
			
			sql = """
					insert into match_attendance(roster_num,match_num,club_num,user_num,status)
					select match_attendance_seq.nextval,?,clubs_num,user_num,1 from clubs_member where clubs_num = ?
					""";
			
			pstmt6 = conn.prepareStatement(sql);
			pstmt6.setLong(1, match_num);
			pstmt6.setLong(2, club_num);
			pstmt6.executeUpdate();
			insertNotificationToMatchParticipants(match_num,"매치가 확정되었습니다","상대팀이 확정되어 매치가 확정되었습니다. 경기 일정을 확인해주세요.");
			insertNotificationToClubMembers(club_num,"매치가 확정되었습니다","경기 일정 확인 후 참가 여부를 선택해주세요.");
			
			conn.commit();
		}catch(Exception e) {
			conn.rollback();
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(null, pstmt6, null);
			DBUtil.executeClose(null, pstmt5, null);
			DBUtil.executeClose(null, pstmt4, null);
			DBUtil.executeClose(null, pstmt3, null);
			DBUtil.executeClose(null, pstmt2, null);
			DBUtil.executeClose(rs, pstmt, conn);
		}
		
	}
	
	// 매치 신청 중복 조회
	// status 1 = 신청중, status 2 = 승인됨
	public boolean hasMatchApplication(long match_num, long club_num) throws Exception {
	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;
	    String sql = null;
	    boolean result = false;

	    try {
	        conn = DBUtil.getConnection();

	        sql = """
	                SELECT COUNT(*)
	                FROM match_applications
	                WHERE match_num = ?
	                  AND club_num = ?
	                  AND status IN (1, 2)
	                """;

	        pstmt = conn.prepareStatement(sql);
	        pstmt.setLong(1, match_num);
	        pstmt.setLong(2, club_num);

	        rs = pstmt.executeQuery();

	        if (rs.next()) {
	            result = rs.getInt(1) > 0;
	        }

	    } catch (Exception e) {
	        throw new Exception(e);
	    } finally {
	        DBUtil.executeClose(rs, pstmt, conn);
	    }

	    return result;
	}
	
	//매치 신청하기
	public void insertMatchApplication(long match_num, long club_num) throws Exception {
	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;

	    try {
	        conn = DBUtil.getConnection();
	        conn.setAutoCommit(false);

	        // 1. 매치 신청 INSERT
	        String sql = """
	                insert into match_applications(apply_num,match_num,club_num)
	                values(match_applications_seq.nextval,?,?)
	                """;
	        pstmt = conn.prepareStatement(sql);
	        pstmt.setLong(1, match_num);
	        pstmt.setLong(2, club_num);
	        pstmt.executeUpdate();  
	        DBUtil.executeClose(null, pstmt, null);
	        pstmt = null;

	        // 2. 홈팀 생성자 정보 조회
	        String selectSql = "SELECT user_num, match_title FROM matches WHERE match_num = ?";
	        pstmt = conn.prepareStatement(selectSql);
	        pstmt.setLong(1, match_num);
	        rs = pstmt.executeQuery();

	        if (rs.next()) {
	            long homeUserNum = rs.getLong("user_num");
	            String matchTitle = rs.getString("match_title");

	            DBUtil.executeClose(rs, pstmt, null);
	            rs = null;
	            pstmt = null;

	            // 3. 홈팀에게 알림 INSERT
	            String notiSql = ""
	                + "INSERT INTO notification ("
	                + "    notification_num, user_num, title, content,"
	                + "    notification_type, is_read, created_at, link_url"
	                + ") VALUES ("
	                + "    notification_seq.NEXTVAL, ?, ?, ?, 2, 0, SYSDATE, ?"
	                + ")";
	            pstmt = conn.prepareStatement(notiSql);
	            pstmt.setLong(1, homeUserNum);
	            pstmt.setString(2, "새 매치 신청");
	            pstmt.setString(3, "\"" + matchTitle + "\" 매치에 새로운 신청이 도착했습니다.");
	            pstmt.setString(4, "/match/received.do");
	            pstmt.executeUpdate();
	        }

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
	        DBUtil.executeClose(rs, pstmt, conn);
	    }
	}
	

	//내가 신청한 매치 조회
	public List<MatchApplicationVO> getMyMatchApplications(long club_num) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		List<MatchApplicationVO> list = null;
		String sql = null;
		
		try {
			conn = DBUtil.getConnection();
			
			sql = """
					SELECT
                ma.apply_num, ma.match_num, ma.club_num, ma.status, ma.applied_at, ma.processed_at,
				m.match_title, m.status AS match_status,
                r.res_date, r.res_time,
                s.name AS stadium_name,
                ch.name AS home_name, ch.photo AS home_photo,
                ca.name AS away_name, ca.photo AS away_photo
                FROM match_applications ma
			    JOIN matches m ON ma.match_num = m.match_num
                JOIN stadium_reservations r ON m.res_num = r.res_num
                JOIN stadiums s ON r.stadium_num = s.stadium_num
                JOIN clubs ch ON m.home_num = ch.club_num
                LEFT JOIN clubs ca ON m.away_num = ca.club_num
                WHERE ma.club_num = ?
                AND ma.status != 4
                ORDER BY ma.applied_at DESC
					""";
			
			pstmt = conn.prepareStatement(sql);
			
			pstmt.setLong(1, club_num);
			
			list = new ArrayList<MatchApplicationVO>();
			rs = pstmt.executeQuery();
			while(rs.next()) {
				MatchApplicationVO vo = new MatchApplicationVO();
				vo.setApply_num(rs.getLong("apply_num"));
	            vo.setMatch_num(rs.getLong("match_num"));
	            vo.setClub_num(rs.getLong("club_num"));
	            vo.setStatus(rs.getInt("status"));
	            vo.setApplied_at(rs.getDate("applied_at"));
	            vo.setProcessed_at(rs.getDate("processed_at"));

	            vo.setMatch_title(rs.getString("match_title"));
	            vo.setMatch_status(rs.getInt("match_status"));

	            vo.setRes_date(rs.getDate("res_date"));
	            vo.setRes_time(rs.getString("res_time"));

	            vo.setStadium_name(rs.getString("stadium_name"));

	            vo.setHome_name(rs.getString("home_name"));
	            vo.setHome_photo(rs.getString("home_photo"));

	            vo.setAway_name(rs.getString("away_name"));
	            vo.setAway_photo(rs.getString("away_photo"));

	            list.add(vo);
			}
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(rs, pstmt, conn);
		}
		return list;
	}
	
	// 내가 신청한 매치 신청 취소
	public void cancelMatchApplication(long apply_num, long club_num) throws Exception {
	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    String sql = null;

	    try {
	        conn = DBUtil.getConnection();

	        sql = """
	            UPDATE match_applications
	            SET status = 4,
	                processed_at = SYSDATE
	            WHERE apply_num = ?
	              AND club_num = ?
	              AND status = 1
	        """;

	        pstmt = conn.prepareStatement(sql);
	        pstmt.setLong(1, apply_num);
	        pstmt.setLong(2, club_num);

	        int count = pstmt.executeUpdate();

	        if (count == 0) {
	            throw new Exception("취소할 수 없는 신청입니다.");
	        }

	    } catch (Exception e) {
	        throw new Exception(e);
	    } finally {
	        DBUtil.executeClose(null, pstmt, conn);
	    }
	}

	
	public List<MatchListVO> getDailyMatches(String date)throws Exception
	{
		System.out.println(date);
		Connection conn = null;
		PreparedStatement pstmt = null;
		String sql = null;
		ResultSet rs = null;
		List<MatchListVO> list = null;
		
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
					
					LEFT JOIN match_results mr
					    ON m.match_num = mr.match_num
					
					WHERE m.away_num IS NOT NULL
					AND TO_CHAR(sr.res_date, 'FMMM/FMDD') = ?
					and hc.status != 3
					and ac.status != 3
					
					ORDER BY sr.res_date, sr.res_time
					""";
					pstmt = conn.prepareStatement(sql);
					pstmt.setString(1, date);
					rs = pstmt.executeQuery();
					list = new ArrayList<>();
					
					while(rs.next())
					{
						MatchListVO match = new MatchListVO();
						match.setMatch_num(rs.getLong("match_num"));
						match.setRes_date(rs.getDate("res_date"));
						match.setRes_time(rs.getString("res_time"));
						match.setStatus(rs.getInt("status"));
						match.setTier(rs.getInt("tier"));
						match.setHome_name(rs.getString("home_team_name"));
						match.setAway_name(rs.getString("away_team_name"));

						match.setHome_photo(rs.getString("home_team_photo"));
						match.setAway_photo(rs.getString("away_team_photo"));
						match.setHome_score(rs.getInt("home_score"));
						match.setAway_score(rs.getInt("away_score"));
						list.add(match);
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
	
	

	//이번달 매치 가져오기
	public int getMonthlyMatch() throws Exception
	{
		Connection conn = null;
		PreparedStatement pstmt = null;
		String sql = null;
		ResultSet rs = null;
		int count  =0;
		LocalDate today = LocalDate.now();
		DateTimeFormatter formatter = DateTimeFormatter.ofPattern("MM");

		String today_date = today.format(formatter);

		try {
		    conn = DBUtil.getConnection();

		    sql = """
		        SELECT COUNT(*)
		        FROM matches m
		        JOIN stadium_reservations sr
		            ON m.res_num = sr.res_num
		        WHERE TO_CHAR(sr.res_date, 'MM') = ?
		    """;
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, today_date);
			rs = pstmt.executeQuery();
			
			if(rs.next())
			{
				count = rs.getInt(1);
			}
		}
		catch (Exception e)
		{
			throw new Exception(e);
			
		}
		finally
		{
			DBUtil.executeClose(rs, pstmt, conn);
		}
		return count;
	}
	 

	//내 경기 조회
	public List<MatchListVO> getMyMatchList(long user_num, String matchStatus) throws Exception {
	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;
	    List<MatchListVO> list = null;
	    String sql = null;
	    String sub_sql = "";
	    int cnt = 0;

	    try {
	        conn = DBUtil.getConnection();

	        if (matchStatus != null && !"".equals(matchStatus.trim())) {
	            sub_sql += " AND m.status = ? ";
	        }

	        sql = """
	            SELECT
	                m.match_num,
	                m.match_title,
	                m.status,
	                m.tier,
	                m.pnum,

	                r.res_date,
	                r.res_time,

	                s.name AS stadium_name,
	                s.s_type,
	                s.address,

	                ch.club_num AS home_num,
	                ch.name AS home_name,
	                ch.photo AS home_photo,

	                ca.club_num AS away_num,
	                ca.name AS away_name,
	                ca.photo AS away_photo,

	                a.status AS my_attendance_status,

	                NVL(mr.home_score, 0) AS home_score,
	                NVL(mr.away_score, 0) AS away_score,
	                mr.win_club,

	                CASE
	                    WHEN mr.match_num IS NULL THEN 0
	                    ELSE 1
	                END AS has_result,

	                CASE
	                    WHEN m.status = 3 AND mr.match_num IS NOT NULL THEN
	                        CASE
	                            WHEN mr.home_score = mr.away_score THEN 0
	                            WHEN mr.win_club = a.club_num THEN 20
	                            ELSE -20
	                        END
	                    ELSE NULL
	                END AS my_club_score,

	                CASE
	                    WHEN m.status = 3 AND mr.match_num IS NOT NULL THEN
	                        CASE
	                            WHEN mr.home_score = mr.away_score THEN 3
	                            WHEN mr.win_club = a.club_num THEN 10
	                            ELSE 0
	                        END
	                        + NVL(pr.goal, 0) * 3
	                        + NVL(pr.assist, 0) * 2
	                    ELSE NULL
	                END AS my_user_score,

	                CASE
	                    WHEN m.status = 3 AND mr.match_num IS NOT NULL THEN
	                        CASE
	                            WHEN mr.home_score = mr.away_score THEN '무승부'
	                            WHEN mr.win_club = a.club_num THEN '승리'
	                            ELSE '패배'
	                        END
	                    ELSE NULL
	                END AS result_text

	            FROM match_attendance a
	            JOIN matches m
	              ON a.match_num = m.match_num
	            JOIN stadium_reservations r
	              ON m.res_num = r.res_num
	            JOIN stadiums s
	              ON r.stadium_num = s.stadium_num
	            JOIN clubs ch
	              ON m.home_num = ch.club_num
	            LEFT JOIN clubs ca
	              ON m.away_num = ca.club_num
	            LEFT JOIN match_results mr
	              ON mr.match_num = m.match_num
	            LEFT JOIN match_player_records pr
	              ON pr.match_num = m.match_num
	             AND pr.user_num = a.user_num

	            WHERE a.user_num = ?
	              AND a.status = 2
	              AND m.status != 4
	            """ + sub_sql +
	            """
	            ORDER BY r.res_date ASC, r.res_time ASC
	            """;

	        pstmt = conn.prepareStatement(sql);
	        pstmt.setLong(++cnt, user_num);

	        if (matchStatus != null && !"".equals(matchStatus.trim())) {
	            pstmt.setInt(++cnt, Integer.parseInt(matchStatus));
	        }

	        rs = pstmt.executeQuery();
	        list = new ArrayList<MatchListVO>();

	        while (rs.next()) {
	            MatchListVO vo = new MatchListVO();

	            vo.setMatch_num(rs.getLong("match_num"));
	            vo.setMatch_title(rs.getString("match_title"));
	            vo.setStatus(rs.getInt("status"));
	            vo.setTier(rs.getInt("tier"));
	            vo.setPnum(rs.getInt("pnum"));

	            vo.setRes_date(rs.getDate("res_date"));
	            vo.setRes_time(rs.getString("res_time"));

	            vo.setStadiumName(rs.getString("stadium_name"));
	            vo.setS_type(rs.getInt("s_type"));
	            vo.setAddress(rs.getString("address"));

	            vo.setHome_num(rs.getLong("home_num"));
	            vo.setHome_name(rs.getString("home_name"));
	            vo.setHome_photo(rs.getString("home_photo"));

	            vo.setAway_num(rs.getLong("away_num"));
	            vo.setAway_name(rs.getString("away_name"));
	            vo.setAway_photo(rs.getString("away_photo"));

	            vo.setMy_attendance_status(rs.getInt("my_attendance_status"));

	            // 경기 결과
	            vo.setHome_score(rs.getInt("home_score"));
	            vo.setAway_score(rs.getInt("away_score"));

	            long winClub = rs.getLong("win_club");
	            if (!rs.wasNull()) {
	                vo.setWin_club(winClub);
	            }

	            vo.setHas_result(rs.getInt("has_result"));

	            int myClubScore = rs.getInt("my_club_score");
	            if (rs.wasNull()) {
	                vo.setMy_club_score(null);
	            } else {
	                vo.setMy_club_score(myClubScore);
	            }

	            int myUserScore = rs.getInt("my_user_score");
	            if (rs.wasNull()) {
	                vo.setMy_user_score(null);
	            } else {
	                vo.setMy_user_score(myUserScore);
	            }
	            vo.setResult_text(rs.getString("result_text"));

	            list.add(vo);
	        }

	    } catch (Exception e) {
	        throw new Exception(e);
	    } finally {
	        DBUtil.executeClose(rs, pstmt, conn);
	    }

	    return list;
	}
	
	
	
	
	
	
	
	
	//심판 기능//
	
	
	//해당 경기의 심판인지 확인
	public boolean isMatchReferee(long match_num,long user_num)throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		String sql = null;
		boolean result = false;
		
		try {
			conn = DBUtil.getConnection();
			
			sql = """
					select count(*) from matches where match_num = ? and ref_num = ?
					""";
			
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, match_num);
			pstmt.setLong(2, user_num);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				result = rs.getInt(1) > 0;
			}
			
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(rs, pstmt, conn);
		}
		return result;
	}
	
	
	//경기 결과가 이미 있는지 확인
	public boolean hasMatchResult(long match_num) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		String sql = null;
		boolean result = false;
		
		try {
			conn = DBUtil.getConnection();
			
			sql = """
					select count(*) from match_results where match_num = ?
					""";
			
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, match_num);
			rs = pstmt.executeQuery();
			
			if(rs.next()) {
				result = rs.getInt(1) > 0;
			}
			
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(rs, pstmt, conn);
		}
		return result;
	}
	
	//경기 결과 입력
	public void insertMatchResult (long match_num, int home_score, int away_score,long user_num) throws Exception {
		 Connection conn = null;
		 PreparedStatement pstmt = null;
		 PreparedStatement pstmt2 = null;
		 PreparedStatement pstmt3 = null;
		 ResultSet rs = null;
		 String sql = null;
		 
		 try {
			 conn = DBUtil.getConnection();
			 
			 conn.setAutoCommit(false);
			 
			 //홈팀/어웨이 팀 번호 조회
			 sql = """
			 		select home_num, away_num from matches where match_num = ?
			 		""";
			 pstmt = conn.prepareStatement(sql);
			 pstmt.setLong(1, match_num);
			 rs = pstmt.executeQuery();
			 
			 long home_num = 0;
			 long away_num = 0;
			 
			 if(rs.next()) {
				 home_num = rs.getLong("home_num");
				 away_num = rs.getLong("away_num");
			 }
			 
			 Long win_club = null;
			 Long lose_club = null;
			 
			 if(home_score > away_score) {
				 win_club = home_num;
				 lose_club = away_num;
			 }else if(home_score < away_score) {
				 win_club = away_num;
				 lose_club = home_num;
			 }
			 
			 sql = """
			 		insert into match_results (result_num,match_num, home_score, away_score, win_club,recorded_by)
			 		values (match_results_seq.nextval,?,?,?,?,?)
			 		""";
			 
			 pstmt2 =conn.prepareStatement(sql);
			 pstmt2.setLong(1, match_num);
			 pstmt2.setInt(2, home_score);
			 pstmt2.setInt(3, away_score);
			 
			 if (win_club == null) {
				 pstmt2.setNull(4, java.sql.Types.NUMERIC);
			 }else {
				 pstmt2.setLong(4, win_club);
			 }
			 pstmt2.setLong(5, user_num);
			 pstmt2.executeUpdate();
			 
			 sql = """
			 		update matches set status = 3 where match_num = ?
			 		""";
			 
			 pstmt3 = conn.prepareStatement(sql);
			 pstmt3.setLong(1, match_num);
			 pstmt3.executeUpdate();
			 
			 applyTierScoreByResult(conn, match_num, win_club, lose_club);
			 
			 insertNotificationToMatchParticipants(
					    match_num,
					    "경기 결과가 등록되었습니다",
					    "경기 결과가 등록되었습니다. 스코어 " + home_score + " : " + away_score + " 를 확인해주세요."
					);
			 
			 conn.commit();
		 }catch(Exception e) {
			 conn.rollback();
			 throw new Exception(e);
		 }finally {
			 DBUtil.executeClose(null, pstmt3, null);
			 DBUtil.executeClose(null, pstmt2, null);
			 DBUtil.executeClose(rs, pstmt, conn);
		 }
	}
	
	
	//내가 심판으로 배정된 경기 목록
	public List<MatchListVO> getRefMatchList(long ref_num, String recordFilter) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		List<MatchListVO> list = null;
		String sql = null;
		String sub_sql = "";
		int cnt = 0;
		
		try {
			conn = DBUtil.getConnection();
			
			if("scheduled".equals(recordFilter)) {
				sub_sql += "and m.status = 1";
			}else if("confirmed".equals(recordFilter)) {
				sub_sql += "and m.status = 2";
			}else if("done".equals(recordFilter)) {
				sub_sql += "and m.status = 3";
			}else if("cancelled".equals(recordFilter)) {
				sub_sql += "and m.status = 4";
			}
			
			sql = """
					select 
						m.match_num,m.match_title,m.status,m.tier,m.pnum,
						r.res_date,r.res_time,
						s.name as stadium_name,s.s_type,s.address,
						ch.club_num as home_num, ch.name as home_name, ch.photo as home_photo,
						ca.club_num as away_num, ca.name as away_name, ca.photo as away_photo,
						mr.home_score, mr.away_score, mr.match_num as result_match_num,
						wc.name as win_name
						from matches m
						join stadium_reservations r on m.res_num = r.res_num
						join stadiums s on r.stadium_num = s.stadium_num
						join clubs ch on m.home_num = ch.club_num
						LEFT JOIN clubs ca ON m.away_num = ca.club_num
			            LEFT JOIN match_results mr ON m.match_num = mr.match_num
			            LEFT JOIN clubs wc ON mr.win_club = wc.club_num
			            WHERE m.ref_num = ?
					""" + sub_sql +
				"""
					ORDER BY r.res_date DESC, r.res_time DESC		
					""";
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(++cnt, ref_num);
			
			rs= pstmt.executeQuery();
			list = new ArrayList<MatchListVO>();
			while(rs.next()) {
				MatchListVO vo = new MatchListVO();
				
				vo.setMatch_num(rs.getLong("match_num"));
	            vo.setMatch_title(rs.getString("match_title"));
	            vo.setStatus(rs.getInt("status"));
	            vo.setTier(rs.getInt("tier"));
	            vo.setPnum(rs.getInt("pnum"));

	            vo.setRes_date(rs.getDate("res_date"));
	            vo.setRes_time(rs.getString("res_time"));

	            vo.setStadiumName(rs.getString("stadium_name"));
	            vo.setS_type(rs.getInt("s_type"));
	            vo.setAddress(rs.getString("address"));

	            vo.setHome_num(rs.getLong("home_num"));
	            vo.setHome_name(rs.getString("home_name"));
	            vo.setHome_photo(rs.getString("home_photo"));

	            vo.setAway_num(rs.getLong("away_num"));
	            vo.setAway_name(rs.getString("away_name"));
	            vo.setAway_photo(rs.getString("away_photo"));

	            vo.setHome_score(rs.getInt("home_score"));
	            vo.setAway_score(rs.getInt("away_score"));
	            vo.setWin_name(rs.getString("win_name"));
	            
	            boolean hasResult = rs.getObject("result_match_num") != null;
	            
	            boolean timePassed = isMatchTimePassed(rs.getDate("res_date"),rs.getString("res_time"));
	            
	            if(vo.getStatus() == 2 && !hasResult && timePassed) {
	            	vo.setCan_record(1);
	            }else {
	            	vo.setCan_record(0);
	            }
	            
	            list.add(vo);
			}
			
			return list;
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(rs, pstmt, conn);
		}
		
	}
	
	//경기 시간 끝났는지 조회
	public boolean isMatchTimePassed(Date resDate, String resTime) throws Exception{
		LocalDate matchDate = resDate.toLocalDate();		//년-월-일
		
		int endHour = Integer.parseInt(resTime.substring(2,4));
		
		LocalDateTime matchEndTime = matchDate.atTime(endHour,0);
		
		LocalDateTime now = LocalDateTime.now();
		
		return now.isAfter(matchEndTime) || now.isEqual(matchEndTime);
	}
	
	
	//기록 입력 대기 경기 목록
	public List<MatchListVO> getRefRecordPendingList(long ref_num) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		List<MatchListVO> list = null;
		String sql = null;
		
		try {
			conn = DBUtil.getConnection();
			
			sql = """
					select
						m.match_num, m.match_title, m.status, m.tier, m.pnum,
						r.res_date, r.res_time,
						s.name as stadium_name, s.s_type, s.address,
						ch.club_num as home_num, ch.name as home_name, ch.photo as home_photo,
						ca.club_num as away_num, ca.name as away_name, ca.photo as away_photo
					FROM matches m
		            JOIN stadium_reservations r ON m.res_num = r.res_num
		            JOIN stadiums s ON r.stadium_num = s.stadium_num
		            JOIN clubs ch ON m.home_num = ch.club_num
		            LEFT JOIN clubs ca ON m.away_num = ca.club_num
		            LEFT JOIN match_results mr ON m.match_num = mr.match_num
		            where m.ref_num = ?
					  and m.status = 2
					  and m.away_num is not null
					  and mr.match_num is null
					order by r.res_date asc, r.res_time asc
					""";
			
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, ref_num);
			
			rs = pstmt.executeQuery();
			list = new ArrayList<MatchListVO>();
			
			while(rs.next()) {
				Date resDate = rs.getDate("res_date");
				String resTime = rs.getString("res_time");
				
				//경기 종료 시간이 아직 안지났으면 목록에 안넣음
				if(!isMatchTimePassed(resDate,resTime)) {
					continue;
				}
				MatchListVO vo = new MatchListVO();

				
				vo.setMatch_num(rs.getLong("match_num"));
	            vo.setMatch_title(rs.getString("match_title"));
	            vo.setStatus(rs.getInt("status"));
	            vo.setTier(rs.getInt("tier"));
	            vo.setPnum(rs.getInt("pnum"));

	            vo.setRes_date(resDate);
	            vo.setRes_time(resTime);

	            vo.setStadiumName(rs.getString("stadium_name"));
	            vo.setS_type(rs.getInt("s_type"));
	            vo.setAddress(rs.getString("address"));

	            vo.setHome_num(rs.getLong("home_num"));
	            vo.setHome_name(rs.getString("home_name"));
	            vo.setHome_photo(rs.getString("home_photo"));

	            vo.setAway_num(rs.getLong("away_num"));
	            vo.setAway_name(rs.getString("away_name"));
	            vo.setAway_photo(rs.getString("away_photo"));

	            vo.setCan_record(1);

	            list.add(vo);
			}
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(rs, pstmt, conn);
		}
		return list;
	}
	
	// 경기 결과 + 선수 개인 기록 수정
	public void updateFullMatchRecord(
	        long match_num,
	        int home_score,
	        int away_score,
	        long user_num,
	        String[] userNums,
	        String[] goals,
	        String[] assists,
	        String[] yellowCards,
	        String[] redCards) throws Exception {

	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    PreparedStatement pstmt2 = null;
	    PreparedStatement pstmt3 = null;
	    PreparedStatement pstmt4 = null;
	    ResultSet rs = null;
	    String sql = null;

	    try {
	        conn = DBUtil.getConnection();
	        conn.setAutoCommit(false);

	        // 1. 기존 점수 반영 되돌리기
	        rollbackClubTierScoreByResult(conn, match_num);
	        rollbackUserTierScoreByMatch(conn, match_num);

	        // 2. 홈팀/어웨이팀 번호 조회
	        sql = """
	            SELECT home_num, away_num
	            FROM matches
	            WHERE match_num = ?
	            """;

	        pstmt = conn.prepareStatement(sql);
	        pstmt.setLong(1, match_num);
	        rs = pstmt.executeQuery();

	        long home_num = 0;
	        long away_num = 0;

	        if (rs.next()) {
	            home_num = rs.getLong("home_num");
	            away_num = rs.getLong("away_num");
	        } else {
	            throw new Exception("경기 정보를 찾을 수 없습니다.");
	        }

	        DBUtil.executeClose(rs, pstmt, null);
	        rs = null;
	        pstmt = null;

	        // 3. 새 승리팀 계산
	        Long win_club = null;

	        if (home_score > away_score) {
	            win_club = home_num;
	        } else if (home_score < away_score) {
	            win_club = away_num;
	        }

	        // 4. 경기 결과 수정
	        sql = """
	            UPDATE match_results
	            SET home_score = ?,
	                away_score = ?,
	                win_club = ?,
	                recorded_by = ?
	            WHERE match_num = ?
	            """;

	        pstmt2 = conn.prepareStatement(sql);
	        pstmt2.setInt(1, home_score);
	        pstmt2.setInt(2, away_score);

	        if (win_club == null) {
	            pstmt2.setNull(3, java.sql.Types.NUMERIC);
	        } else {
	            pstmt2.setLong(3, win_club);
	        }

	        pstmt2.setLong(4, user_num);
	        pstmt2.setLong(5, match_num);

	        int updateCount = pstmt2.executeUpdate();

	        if (updateCount == 0) {
	            throw new Exception("수정할 경기 결과가 없습니다.");
	        }

	        // 5. 기존 선수 기록 삭제
	        sql = """
	            DELETE FROM match_player_records
	            WHERE match_num = ?
	            """;

	        pstmt3 = conn.prepareStatement(sql);
	        pstmt3.setLong(1, match_num);
	        pstmt3.executeUpdate();

	        // 6. 새 선수 기록 다시 INSERT
	        if (userNums != null && userNums.length > 0) {
	            sql = """
	                INSERT INTO match_player_records
	                    (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards)
	                VALUES
	                    (match_player_records_seq.NEXTVAL, ?, ?, ?, ?, ?, ?)
	                """;

	            pstmt4 = conn.prepareStatement(sql);

	            for (int i = 0; i < userNums.length; i++) {
	                long player_user_num = Long.parseLong(userNums[i]);
	                int goal = Integer.parseInt(goals[i]);
	                int assist = Integer.parseInt(assists[i]);
	                int yellow = Integer.parseInt(yellowCards[i]);
	                int red = Integer.parseInt(redCards[i]);

	                pstmt4.setLong(1, match_num);
	                pstmt4.setLong(2, player_user_num);
	                pstmt4.setInt(3, goal);
	                pstmt4.setInt(4, assist);
	                pstmt4.setInt(5, yellow);
	                pstmt4.setInt(6, red);

	                pstmt4.addBatch();
	            }

	            pstmt4.executeBatch();
	        }

	        // 7. 새 결과 기준 점수 다시 반영
	        applyClubTierScoreByMatch(conn, match_num);
	        applyUserTierScoreByMatch(conn, match_num);
	        insertNotificationToMatchParticipants(
				    match_num,
				    "경기 결과가 수정되었습니다",
				    "경기 결과가 수정되었습니다. 스코어 " + home_score + " : " + away_score + " 를 확인해주세요."
				);
	        conn.commit();

	    } catch (Exception e) {
	        if (conn != null) {
	            conn.rollback();
	        }
	        throw new Exception(e);
	    } finally {
	        DBUtil.executeClose(null, pstmt4, null);
	        DBUtil.executeClose(null, pstmt3, null);
	        DBUtil.executeClose(null, pstmt2, null);
	        DBUtil.executeClose(rs, pstmt, conn);
	    }
	}
	
	//선수 개인 기록 입력 대상 조회
	public List<MatchPlayerRecordVO> getPlayerRecordList(long match_num) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		List<MatchPlayerRecordVO> list = null;
		String sql = null;
		
		try {
			conn = DBUtil.getConnection();
			
			sql = """
					select
						a.match_num, a.user_num,
						u.nickname as name, u.profile_image,
						c.name as club_name, c.photo as club_photo,
						nvl(pr.goal,0) as goal,
						nvl(pr.assist,0) as assist,
						nvl(pr.yellow_cards,0) as yellow_cards,
						nvl(pr.red_cards,0) as red_cards
					from match_attendance a
					join users u on a.user_num = u.user_num
					join clubs c on a.club_num = c.club_num
					left join match_player_records pr
						 on pr.match_num = a.match_num
						 and pr.user_num = a.user_num
					where a.match_num = ?
					and a.status = 2
					order by a.club_num asc, u.nickname asc
					""";
			
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, match_num);
			
			rs = pstmt.executeQuery();
			list = new ArrayList<MatchPlayerRecordVO>();
			
			while(rs.next()) {
				MatchPlayerRecordVO vo = new MatchPlayerRecordVO();
				
				vo.setMatch_num(rs.getLong("match_num"));
	            vo.setUser_num(rs.getLong("user_num"));

	            vo.setName(rs.getString("name"));
	            vo.setProfile_image(rs.getString("profile_image"));
	            vo.setClub_name(rs.getString("club_name"));
	            vo.setClub_photo(rs.getString("club_photo"));

	            vo.setGoal(rs.getInt("goal"));
	            vo.setAssist(rs.getInt("assist"));
	            vo.setYellow_cards(rs.getInt("yellow_cards"));
	            vo.setRed_cards(rs.getInt("red_cards"));

	            list.add(vo);
			}
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(rs, pstmt, conn);
		}
		return list;
	}
	
	
	//선수 개인 기록 저장
	public void savePlayerRecords(long match_num, String userNums[], String goals[],String assists[],String yellowCards[], String redCards[]) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		PreparedStatement pstmt2 = null;
		String sql = null;
		
		try {
			conn = DBUtil.getConnection();
			conn.setAutoCommit(false);
			
			sql = """
					delete from match_player_records where match_num = ?
					""";
			
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, match_num);
			pstmt.executeUpdate();
			
			sql = """
					insert into match_player_records (record_num, match_num, user_num, goal,assist,yellow_cards,red_cards)
					values (match_player_records_seq.nextval,?,?,?,?,?,?)
					""";
			
			pstmt2 = conn.prepareStatement(sql);
			
			for (int i = 0; i<userNums.length; i++) {
				long user_num = Long.parseLong(userNums[i]);
				int goal = Integer.parseInt(goals[i]);
				int assist = Integer.parseInt(assists[i]);
				int yellow = Integer.parseInt(yellowCards[i]);
				int red = Integer.parseInt(redCards[i]);
				
				pstmt2.setLong(1, match_num);
				pstmt2.setLong(2, user_num);
				pstmt2.setInt(3, goal);
				pstmt2.setInt(4, assist);
				pstmt2.setInt(5, yellow);
				pstmt2.setInt(6, red);
				
				pstmt2.addBatch();
			}
			pstmt2.executeBatch();
			
			
			conn.commit();
		}catch(Exception e) {
			conn.rollback();
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(null, pstmt2, null);
			DBUtil.executeClose(null, pstmt, conn);
		}
	}
	
	// 경기 상세 - 저장된 선수 개인 기록 조회
	public List<MatchPlayerRecordVO> getMatchPlayerRecordResultList(long match_num) throws Exception {
	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;
	    List<MatchPlayerRecordVO> list = null;
	    String sql = null;

	    try {
	        conn = DBUtil.getConnection();

	        sql = """
	            SELECT
	                pr.record_num,
	                pr.match_num,
	                pr.user_num,
	                pr.goal,
	                pr.assist,
	                pr.yellow_cards,
	                pr.red_cards,
	                pr.created_at,
	                u.nickname AS name,
	                u.profile_image,
	                c.name AS club_name,
	                c.photo AS club_photo
	            FROM match_player_records pr
	            JOIN users u ON pr.user_num = u.user_num
	            JOIN match_attendance a
	                 ON pr.match_num = a.match_num
	                AND pr.user_num = a.user_num
	            JOIN clubs c ON a.club_num = c.club_num
	            WHERE pr.match_num = ?
	            ORDER BY c.club_num ASC, u.nickname ASC
	            """;

	        pstmt = conn.prepareStatement(sql);
	        pstmt.setLong(1, match_num);

	        rs = pstmt.executeQuery();
	        list = new ArrayList<MatchPlayerRecordVO>();

	        while (rs.next()) {
	            MatchPlayerRecordVO vo = new MatchPlayerRecordVO();

	            vo.setRecord_num(rs.getLong("record_num"));
	            vo.setMatch_num(rs.getLong("match_num"));
	            vo.setUser_num(rs.getLong("user_num"));

	            vo.setGoal(rs.getInt("goal"));
	            vo.setAssist(rs.getInt("assist"));
	            vo.setYellow_cards(rs.getInt("yellow_cards"));
	            vo.setRed_cards(rs.getInt("red_cards"));
	            vo.setCreated_at(rs.getDate("created_at"));

	            vo.setName(rs.getString("name"));
	            vo.setProfile_image(rs.getString("profile_image"));
	            vo.setClub_name(rs.getString("club_name"));
	            vo.setClub_photo(rs.getString("club_photo"));

	            list.add(vo);
	        }

	    } catch (Exception e) {
	        throw new Exception(e);
	    } finally {
	        DBUtil.executeClose(rs, pstmt, conn);
	    }
	    return list;
	}
	
	//시간이 지난 매치 상태 자동 변경
	public void updateExpiredMatchStatus() throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		String sql = null;
		
		try {
			conn = DBUtil.getConnection();
			
			sql = """
					update matches m 
					set m.status = 
						case
							when m.status = 1 then 4
							when m.status = 2 then 3
						end
					where m.status in (1,2)
					and exists (
						select 1
						from stadium_reservations r
						where r.res_num = m.res_num
						 and trunc(r.res_date) + (to_number(substr(r.res_time,3,2))/24) <= sysdate
						 )	
					""";
			
			pstmt = conn.prepareStatement(sql);
			pstmt.executeUpdate();
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(null, pstmt, conn);
		}
	}
		
		
	//클럽 tier_score 변경
	private void updateClubTierScore(Connection conn,long club_num, int score) throws Exception{
		PreparedStatement pstmt = null;
		String sql = null;
		
		try {
			sql = """
					update clubs
					set tier_score = greatest(nvl(tier_score,0) + ?,0)
					where club_num = ?
					""";
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, score);
			pstmt.setLong(2, club_num);
			pstmt.executeUpdate();
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(null, pstmt, null);
		}
	}
	
	
	// 개인 tier_score 반영
	// 새 개인 tier_score 반영
	private void applyUserTierScoreByMatch(Connection conn, long match_num) throws Exception {
	    PreparedStatement pstmt = null;
	    String sql = null;

	    try {
	        sql = """
	            UPDATE users u
	            SET tier_score = GREATEST(
	                NVL(u.tier_score, 0) + NVL((
	                    SELECT
	                        CASE
	                            WHEN mr.home_score = mr.away_score THEN 3
	                            WHEN ma.club_num = mr.win_club THEN 10
	                            ELSE 0
	                        END
	                        + NVL(pr.goal, 0) * 3
	                        + NVL(pr.assist, 0) * 2
	                    FROM match_attendance ma
	                    JOIN match_results mr
	                      ON ma.match_num = mr.match_num
	                    LEFT JOIN match_player_records pr
	                      ON ma.match_num = pr.match_num
	                     AND ma.user_num = pr.user_num
	                    WHERE ma.match_num = ?
	                      AND ma.user_num = u.user_num
	                      AND ma.status = 2
	                ), 0),
	                0
	            )
	            WHERE u.user_num IN (
	                SELECT user_num
	                FROM match_attendance
	                WHERE match_num = ?
	                  AND status = 2
	            )
	            """;

	        pstmt = conn.prepareStatement(sql);
	        pstmt.setLong(1, match_num);
	        pstmt.setLong(2, match_num);
	        pstmt.executeUpdate();

	    } finally {
	        DBUtil.executeClose(null, pstmt, null);
	    }
	}
	
	// 개인 tier_score 반영 - Action에서 호출용
	public void applyUserTierScoreByMatch(long match_num) throws Exception {
	    Connection conn = null;

	    try {
	        conn = DBUtil.getConnection();
	        conn.setAutoCommit(false);

	        applyUserTierScoreByMatch(conn, match_num);

	        conn.commit();

	    } catch (Exception e) {
	        if (conn != null) conn.rollback();
	        throw new Exception(e);
	    } finally {
	        DBUtil.executeClose(null, null, conn);
	    }
	}
	
	
	
	// 기존 경기 결과 기준 클럽 점수 되돌리기
	private void rollbackClubTierScoreByResult(Connection conn, long match_num) throws Exception {
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;
	    String sql = null;

	    Long homeNum = null;
	    Long awayNum = null;
	    Long winClub = null;

	    try {
	        sql = """
	            SELECT m.home_num, m.away_num, r.win_club
	            FROM matches m
	            JOIN match_results r ON m.match_num = r.match_num
	            WHERE m.match_num = ?
	            """;

	        pstmt = conn.prepareStatement(sql);
	        pstmt.setLong(1, match_num);
	        rs = pstmt.executeQuery();

	        if (rs.next()) {
	            homeNum = rs.getLong("home_num");
	            awayNum = rs.getLong("away_num");

	            long tempWinClub = rs.getLong("win_club");
	            if (!rs.wasNull()) {
	                winClub = tempWinClub;
	            }
	        }

	        // 무승부였으면 클럽 점수 변화가 없었으므로 되돌릴 것도 없음
	        if (winClub == null) {
	            return;
	        }

	        Long loseClub;

	        if (winClub.equals(homeNum)) {
	            loseClub = awayNum;
	        } else {
	            loseClub = homeNum;
	        }

	        // 기존 승리팀은 +20을 받았으므로 -20
	        updateClubTierScore(conn, winClub, -20);

	        // 기존 패배팀은 -20을 받았으므로 +20
	        updateClubTierScore(conn, loseClub, 20);

	    } finally {
	        DBUtil.executeClose(rs, pstmt, null);
	    }
	}
	
	// 새 경기 결과 기준 클럽 점수 반영
	private void applyClubTierScoreByMatch(Connection conn, long match_num) throws Exception {
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;
	    String sql = null;

	    Long homeNum = null;
	    Long awayNum = null;
	    Long winClub = null;

	    try {
	        sql = """
	            SELECT m.home_num, m.away_num, r.win_club
	            FROM matches m
	            JOIN match_results r ON m.match_num = r.match_num
	            WHERE m.match_num = ?
	            """;

	        pstmt = conn.prepareStatement(sql);
	        pstmt.setLong(1, match_num);
	        rs = pstmt.executeQuery();

	        if (rs.next()) {
	            homeNum = rs.getLong("home_num");
	            awayNum = rs.getLong("away_num");

	            long tempWinClub = rs.getLong("win_club");
	            if (!rs.wasNull()) {
	                winClub = tempWinClub;
	            }
	        }

	        // 무승부면 클럽 점수 변동 없음
	        if (winClub == null) {
	            return;
	        }

	        Long loseClub;

	        if (winClub.equals(homeNum)) {
	            loseClub = awayNum;
	        } else {
	            loseClub = homeNum;
	        }

	        // 승리팀 +20
	        updateClubTierScore(conn, winClub, 20);

	        // 패배팀 -20
	        updateClubTierScore(conn, loseClub, -20);

	    } finally {
	        DBUtil.executeClose(rs, pstmt, null);
	    }
	}
	
	// 기존 개인 tier_score 되돌리기
	private void rollbackUserTierScoreByMatch(Connection conn, long match_num) throws Exception {
	    PreparedStatement pstmt = null;
	    String sql = null;

	    try {
	        sql = """
	            UPDATE users u
	            SET tier_score = GREATEST(
	                NVL(u.tier_score, 0) - NVL((
	                    SELECT
	                        CASE
	                            WHEN mr.home_score = mr.away_score THEN 3
	                            WHEN ma.club_num = mr.win_club THEN 10
	                            ELSE 0
	                        END
	                        + NVL(pr.goal, 0) * 3
	                        + NVL(pr.assist, 0) * 2
	                    FROM match_attendance ma
	                    JOIN match_results mr
	                      ON ma.match_num = mr.match_num
	                    LEFT JOIN match_player_records pr
	                      ON ma.match_num = pr.match_num
	                     AND ma.user_num = pr.user_num
	                    WHERE ma.match_num = ?
	                      AND ma.user_num = u.user_num
	                      AND ma.status = 2
	                ), 0),
	                0
	            )
	            WHERE u.user_num IN (
	                SELECT user_num
	                FROM match_attendance
	                WHERE match_num = ?
	                  AND status = 2
	            )
	            """;

	        pstmt = conn.prepareStatement(sql);
	        pstmt.setLong(1, match_num);
	        pstmt.setLong(2, match_num);
	        pstmt.executeUpdate();

	    } finally {
	        DBUtil.executeClose(null, pstmt, null);
	    }
	}
	
	
	
	// 승패에 따라 클럽/참가 유저 점수 반영
	private void applyTierScoreByResult(Connection conn, long match_num, Long winClub, Long loseClub) throws Exception {
	    // 무승부면 점수 변동 없음
	    if (winClub == null || loseClub == null) {
	        return;
	    }

	    // 승리팀 +20
	    updateClubTierScore(conn, winClub, 20);
	    
	    // 패배팀 -20
	    updateClubTierScore(conn, loseClub, -20);
	}
	
	
	
	//클럽 멤버 전체에게 알림 보내기
	private void insertNotificationToClubMembers(long club_num, String title, String content) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		String sql = null;
		
		try {
			conn = DBUtil.getConnection();
			
			sql = """
					insert into notification
						(notification_num,user_num,title,content,notification_type,is_read,created_at)
					select
						notification_seq.nextval,cm.user_num,?,?,2,0,sysdate
					from clubs_member cm
					where cm.clubs_num = ?
					and cm.status = 1
					""";
			
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, title);
			pstmt.setString(2, content);
			pstmt.setLong(3, club_num);
			
			pstmt.executeUpdate();
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(null, pstmt, conn);
		}
	}
	
	//해당 매치 참가자들에게 알림 보내기
	private void insertNotificationToMatchParticipants(long match_num, String title, String content) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		String sql = null;
		
		try {
			conn = DBUtil.getConnection();
			
			sql = """
					insert into notification
						(notification_num, user_num, title, content, notification_type,is_read,created_at)
					select 
						notification_seq.nextval, x.user_num,?,?,2,0,sysdate
					from(
						select distinct a.user_num from match_attendance a where a.match_num = ?
						and a.status in (1,2)) x
					""";
			
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, title);
			pstmt.setString(2, content);
			pstmt.setLong(3, match_num);
			
			pstmt.executeUpdate();
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(null, pstmt, conn);
		}
	}
	
	//나중에 들어온 클럽원들에게도 매치 attendance 추가
	public void insertMissingAttendanceForNewMember(long club_num, long user_num) throws Exception {
	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    String sql = null;

	    try {
	        conn = DBUtil.getConnection();

	        sql = """
	            INSERT INTO match_attendance
	                (roster_num, match_num, club_num, user_num, status)
	            SELECT
	                match_attendance_seq.NEXTVAL,
	                m.match_num,
	                ?,
	                ?,
	                1
	            FROM matches m
	            WHERE m.status IN (1, 2)
	              AND (
	                    m.home_num = ?
	                    OR m.away_num = ?
	                  )
	              AND NOT EXISTS (
	                    SELECT 1
	                    FROM match_attendance a
	                    WHERE a.match_num = m.match_num
	                      AND a.user_num = ?
	                  )
	            """;

	        pstmt = conn.prepareStatement(sql);
	        pstmt.setLong(1, club_num);
	        pstmt.setLong(2, user_num);
	        pstmt.setLong(3, club_num);
	        pstmt.setLong(4, club_num);
	        pstmt.setLong(5, user_num);

	        pstmt.executeUpdate();

	    } catch (Exception e) {
	        throw new Exception(e);
	    } finally {
	        DBUtil.executeClose(null, pstmt, conn);
	    }
	}
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
}

