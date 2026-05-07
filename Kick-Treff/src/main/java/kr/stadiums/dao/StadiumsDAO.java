package kr.stadiums.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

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
				stadiums.setStats(rs.getInt("status"));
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
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
}
