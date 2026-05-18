package kr.stadiums.dao;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.match.vo.Stadium_ReservationVO;
import kr.stadiums.vo.StadiumsVO;
import kr.util.DBUtil;

public class StadiumsDAO {
	private static StadiumsDAO instance = new StadiumsDAO();
	
	public static StadiumsDAO getInstance() {
		return instance;
	}
	
	private StadiumsDAO() {}
	
	
	//구장 개설
	//구장 수정
	
	//stadium_num을 통한 구장 정보 가져오기
	public StadiumsVO getStadium(long stadium_num) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		String sql = null;
		StadiumsVO stadium = null;
		
		try {
			conn = DBUtil.getConnection();
			
			sql = "select * from stadiums where stadium_num = ?";
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, stadium_num);
			rs = pstmt.executeQuery();
			stadium = new StadiumsVO();
			
			if(rs.next()) {
				stadium.setStadium_num(rs.getLong("stadium_num"));
				stadium.setName(rs.getString("name"));
				stadium.setAddress(rs.getString("address"));
				stadium.setPhoto(rs.getString("photo"));
				stadium.setStatus(rs.getInt("status"));
				stadium.setDescri(rs.getString("descri"));
				stadium.setPhone(rs.getString("phone"));
				stadium.setS_type(rs.getInt("s_type"));
				stadium.setOpen_time(rs.getInt("open_time"));
				stadium.setClose_time(rs.getInt("close_time"));
				stadium.setFee(rs.getInt("fee"));
				stadium.setUser_num(rs.getLong("user_num"));
			}
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(rs, pstmt, conn);
		}
		return stadium;
	}
	
	
	//stadium_num을 통한 구장 예약 정보 가져오기
	public List<Stadium_ReservationVO> getStadiumReservationList(long stadium_num,String res_date) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		List<Stadium_ReservationVO> stadium_reservationList = null;
		String sql = null;
		
		try {
			conn = DBUtil.getConnection();
			
			sql = "select * from stadium_reservations where stadium_num = ? and trunc(res_date) = to_date(?,'yyyy-mm-dd')";
			
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, stadium_num);
			pstmt.setString(2, res_date);
			rs = pstmt.executeQuery();
			stadium_reservationList = new ArrayList<Stadium_ReservationVO>();
			while(rs.next()) {
				Stadium_ReservationVO stadium = new Stadium_ReservationVO();
				stadium.setRes_num(rs.getLong("res_num"));
				stadium.setStadium_num(rs.getLong("stadium_num"));
				stadium.setUser_num(rs.getLong("user_num"));
				stadium.setRes_date(rs.getDate("res_date"));
				stadium.setRes_time(rs.getString("res_time"));
				stadium.setStatus(rs.getInt("status"));
				stadium.setRef_num(rs.getLong("ref_num"));
				stadium_reservationList.add(stadium);
			}
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(rs, pstmt, conn);
		}
		return stadium_reservationList;
	}
	
	//구장 총레코드수(검색 레코드 수)
	public int getStadiumCount(String region) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		String sql = null;
		String sub_sql = "";
		int count = 0;
		
		try {
			conn = DBUtil.getConnection();
			
			if(region != null && !"".equals(region.trim())) {
				sub_sql += " where address like '%' || ? || '%'";
			}
			
			sql = "select count(*) from stadiums" +sub_sql;
			
			pstmt = conn.prepareStatement(sql);
			if(region != null && !"".equals(region.trim())) {
				pstmt.setString(1, region);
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
	
	//구장 조회(검색 필터)
	public List<StadiumsVO> getListStadiums(int start,int end,String region) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		List<StadiumsVO> list = null;
		String sql = null;
		String sub_sql ="";
		int cnt = 0;
		
		try {
			conn = DBUtil.getConnection();
			
			if(region != null && !"".equals(region.trim())) {
				sub_sql = " where address like '%' || ? || '%' ";
			}
			
			sql = "select * from stadiums" +sub_sql +" order by stadium_num desc offset ? rows fetch next ? rows only";
			
			pstmt = conn.prepareStatement(sql);
			
			if(region != null && !"".equals(region.trim())) {
				pstmt.setString(++cnt, region.trim());
			}
			
			pstmt.setInt(++cnt, start - 1);
			pstmt.setInt(++cnt, end - start + 1);
			
			rs = pstmt.executeQuery();
			list = new ArrayList<StadiumsVO>();
			
			while(rs.next()) {
				StadiumsVO stadiums = new StadiumsVO();
				stadiums.setStadium_num(rs.getLong("stadium_num"));
				stadiums.setName(rs.getString("name"));
				stadiums.setAddress(rs.getString("address"));
				stadiums.setPhoto(rs.getString("photo"));
				stadiums.setStatus(rs.getInt("status"));
				stadiums.setDescri(rs.getString("descri"));
				stadiums.setPhone(rs.getString("phone"));
				stadiums.setS_type(rs.getInt("s_type"));
				stadiums.setOpen_time(rs.getInt("open_time"));
				stadiums.setClose_time(rs.getInt("close_time"));
				stadiums.setFee(rs.getInt("fee"));
				stadiums.setUser_num(rs.getLong("user_num"));
				
				list.add(stadiums);
			}
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(rs, pstmt, conn);
		}
		return list;
	}
	
	//구장 삭제
	
	
	//심판이 속해있는 구장 목록 가져오기
	public List<StadiumsVO> getRefStadiumList (long user_num) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		List<StadiumsVO> list = null;
		String sql = null;
		
		try {
			conn = DBUtil.getConnection();
			
			sql = "select * from stadiums where user_num = ? order by stadium_num desc";
			
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, user_num);
			
			list = new ArrayList<StadiumsVO>();
			rs = pstmt.executeQuery();
			
			while(rs.next()) {
				StadiumsVO stadium = new StadiumsVO();

	            stadium.setStadium_num(rs.getLong("stadium_num"));
	            stadium.setName(rs.getString("name"));
	            stadium.setAddress(rs.getString("address"));
	            stadium.setPhoto(rs.getString("photo"));
	            stadium.setStatus(rs.getInt("status"));
	            stadium.setDescri(rs.getString("descri"));
	            stadium.setPhone(rs.getString("phone"));
	            stadium.setS_type(rs.getInt("s_type"));
	            stadium.setOpen_time(rs.getInt("open_time"));
	            stadium.setClose_time(rs.getInt("close_time"));
	            stadium.setFee(rs.getInt("fee"));
	            stadium.setUser_num(rs.getLong("user_num"));

	            list.add(stadium);
	            
			}
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(rs, pstmt, conn);
		}
		return list;
	}
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
}
