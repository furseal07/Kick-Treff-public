package kr.users.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.List;

import org.mindrot.jbcrypt.BCrypt;

import kr.users.vo.UsersVO;
import kr.util.DBUtil;
//
public class UsersDAO {

	//Singleton 패턴
	private static UsersDAO instance = new UsersDAO();

	public static UsersDAO getInstance() 
	{
		return instance;
	}

	public UsersDAO()
	{

	}
	//회원 가입
	public void insertUser(UsersVO user, int mainPosition, int[] subPositions)
	        throws Exception {

	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;

	    String sql = null;
	    long user_num = 0;

	    try {
	        conn = DBUtil.getConnection();
	        conn.setAutoCommit(false);

	        // 1. PK 생성
	        sql = "select users_seq.nextval from dual";
	        pstmt = conn.prepareStatement(sql);
	        rs = pstmt.executeQuery();

	        if (rs.next()) {
	            user_num = rs.getLong(1);
	        }

	        // 2. 사용자 insert
	        sql = """
	            insert into users 
	            (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, created_at)
	            values (?,?,?,?,?,?,?,?,?,?,?,?,sysdate)
	        """;

	        pstmt = conn.prepareStatement(sql);

	        int cnt = 0;
	        pstmt.setLong(++cnt, user_num);
	        pstmt.setString(++cnt, user.getLogin_id());
	        pstmt.setString(++cnt, user.getPasswd());
	        pstmt.setString(++cnt, user.getName());
	        pstmt.setString(++cnt, user.getNickname());
	        pstmt.setString(++cnt, user.getEmail());
	        pstmt.setString(++cnt, user.getPhone());
	        pstmt.setInt(++cnt, user.getGender());
	        pstmt.setDate(++cnt, user.getBirth_date());
	        pstmt.setString(++cnt, user.getZipcode());
	        pstmt.setString(++cnt, user.getAddress_basic());
	        pstmt.setString(++cnt, user.getAddress_detail());

	        pstmt.executeUpdate();


	        sql = """
	            insert into user_position
	            (position_num, user_num, position, is_primary, created_at)
	            values (user_position_seq.nextval, ?, ?, 1, sysdate)
	        """;

	        pstmt = conn.prepareStatement(sql);
	        pstmt.setLong(1, user_num);
	        pstmt.setInt(2, mainPosition);
	        pstmt.executeUpdate();

	        // 4. 부 포지션 (선택)
	        if (subPositions != null && subPositions.length > 0) {

	            sql = """
	                insert into user_position
	                (position_num, user_num, position, is_primary, created_at)
	                values (user_position_seq.nextval, ?, ?, 2, sysdate)
	            """;

	            pstmt = conn.prepareStatement(sql);

	            for (int sub : subPositions) {

	                // 주 포지션과 중복 방지
	                if (sub == mainPosition) continue;

	                pstmt.setLong(1, user_num);
	                pstmt.setInt(2, sub);
	                pstmt.executeUpdate();
	            }
	        }

	        conn.commit();

	    } catch (Exception e) {
	        if (conn != null) conn.rollback();
	        throw e;

	    } finally {
	        DBUtil.executeClose(rs, pstmt, conn);
	    }
	}
	
	//ID 중복 체크,로그인 처리
		public UsersVO checkMember(String id)
				                    throws Exception{
			Connection conn = null;
			PreparedStatement pstmt = null;
			ResultSet rs = null;
			UsersVO user = null;
			String sql = null;
			
			try {
				//커넥션풀로부터 커넥션 할당
				conn = DBUtil.getConnection();
				//SQL문 작성
				sql = """
						SELECT * from users 
						WHERE login_id=?
						""";
				//PreparedStatement 객체 생성
				pstmt = conn.prepareStatement(sql);
				//?에 데이터 바인딩
				pstmt.setString(1, id);
				//SQL문 실행
				rs = pstmt.executeQuery();
				if(rs.next()) {
					user = new UsersVO();
					user.setUser_num(rs.getLong("user_num"));
					user.setLogin_id(rs.getString("login_id"));
					user.setRole(rs.getInt("role"));;
					user.setPasswd(rs.getString("passwd"));
					user.setStatus(rs.getInt("status"));
					user.setProfile_image(rs.getString("profile_image"));
					//회원탈퇴시 필요
					user.setEmail(rs.getString("email"));
				}
			}catch(Exception e) {
				throw new Exception(e);
			}finally {
				DBUtil.executeClose(rs, pstmt, conn);
			}		
			return user;
		}
		
		
		//Id 찾기
				public UsersVO getId(String name, String email, String phone)
						                    throws Exception{
					Connection conn = null;
					PreparedStatement pstmt = null;
					ResultSet rs = null;
					UsersVO user = null;
					String sql = null;
					
					try {
						//커넥션풀로부터 커넥션 할당
						conn = DBUtil.getConnection();
						//SQL문 작성
						sql = """
								SELECT * from users 
								WHERE name=? and email=? and phone=?
								""";
						//PreparedStatement 객체 생성
						pstmt = conn.prepareStatement(sql);
						//?에 데이터 바인딩
						pstmt.setString(1, name);
						pstmt.setString(2, email);
						pstmt.setString(3, phone);
						//SQL문 실행
						rs = pstmt.executeQuery();
						if(rs.next()) {
							user = new UsersVO();
							user.setUser_num(rs.getLong("user_num"));
							user.setLogin_id(rs.getString("login_id"));
							user.setRole(rs.getInt("role"));;
							user.setPasswd(rs.getString("passwd"));
							user.setStatus(rs.getInt("status"));
							user.setProfile_image(rs.getString("profile_image"));
							//회원탈퇴시 필요
							user.setEmail(rs.getString("email"));
						}
					}catch(Exception e) {
						throw new Exception(e);
					}finally {
						DBUtil.executeClose(rs, pstmt, conn);
					}		
					return user;
				}
		

				//Password 찾기
						public UsersVO getPasswd(String id,String name, String email, String phone)
								                    throws Exception{
							Connection conn = null;
							PreparedStatement pstmt = null;
							ResultSet rs = null;
							UsersVO user = null;
							String sql = null;
							
							try {
								//커넥션풀로부터 커넥션 할당
								conn = DBUtil.getConnection();
								//SQL문 작성
								sql = """
										SELECT * from users 
										WHERE login_id= ? and name=? and email=? and phone=?
										""";
								//PreparedStatement 객체 생성
								pstmt = conn.prepareStatement(sql);
								//?에 데이터 바인딩
								pstmt.setString(1, id);
								pstmt.setString(2, name);
								pstmt.setString(3, email);
								pstmt.setString(4, phone);
								//SQL문 실행
								rs = pstmt.executeQuery();
								if(rs.next()) {
									user = new UsersVO();
									user.setUser_num(rs.getLong("user_num"));
									user.setLogin_id(rs.getString("login_id"));
									user.setRole(rs.getInt("role"));;
									user.setPasswd(rs.getString("passwd"));
									user.setStatus(rs.getInt("status"));
									user.setProfile_image(rs.getString("profile_image"));
									//회원탈퇴시 필요
									user.setEmail(rs.getString("email"));
								}
							}catch(Exception e) {
								throw new Exception(e);
							}finally {
								DBUtil.executeClose(rs, pstmt, conn);
							}		
							return user;
						}
		
		//nickname 중복 체크
		public boolean checkNick(String nickname)throws Exception
		{
			Connection conn = null;
			PreparedStatement pstmt = null;
			ResultSet rs = null;
			boolean exist = false;
			String sql = null;
			
			try {
				//커넥션풀로부터 커넥션 할당
				conn = DBUtil.getConnection();
				//SQL문 작성
				sql = """
						SELECT * from users 
						WHERE nickname=?
						""";
				//PreparedStatement 객체 생성
				pstmt = conn.prepareStatement(sql);
				//?에 데이터 바인딩
				pstmt.setString(1, nickname);
				//SQL문 실행
				rs = pstmt.executeQuery();
				if(rs.next()) {
					exist = true;
				
				}
			}catch(Exception e) {
				throw new Exception(e);
			}finally {
				DBUtil.executeClose(rs, pstmt, conn);
			}		
			return exist;
		}
		
		//email 중복 체크
		public boolean checkEmail(String email)throws Exception
		{
			Connection conn = null;
			PreparedStatement pstmt = null;
			ResultSet rs = null;
			boolean exist = false;
			String sql = null;
			
			try {
				//커넥션풀로부터 커넥션 할당
				conn = DBUtil.getConnection();
				//SQL문 작성
				sql = """
						SELECT * from users 
						WHERE email=?
						""";
				//PreparedStatement 객체 생성
				pstmt = conn.prepareStatement(sql);
				//?에 데이터 바인딩
				pstmt.setString(1, email);
				//SQL문 실행
				rs = pstmt.executeQuery();
				if(rs.next()) {
					exist = true;
				
				}
			}catch(Exception e) {
				throw new Exception(e);
			}finally {
				DBUtil.executeClose(rs, pstmt, conn);
			}		
			return exist;
		}
		
		
		//마지막 로그인 시간 갱신
		public void updateLastLogin(long user_num)throws Exception
		{
			Connection conn = null;
			PreparedStatement pstmt = null;
			String sql = null;
			
			try
			{
				conn = DBUtil.getConnection();
				sql = "update users set last_login_at=sysdate where user_num =?";
				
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
		
		//top 10 유저 랭킹 가져오기
		
		
		//비밀번호 갱신 메서드
		
		public void updatePasswd(String user_id, String newpass)throws Exception
		{
			Connection conn = null;
			PreparedStatement pstmt = null;
			String sql = null;
			
			try
			{
				conn = DBUtil.getConnection();
				sql = "update users set passwd=? where login_id = ?";
				pstmt = conn.prepareStatement(sql);
				pstmt.setString(1,newpass);
				pstmt.setString(2, user_id);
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
		
		 /**
	     * 비밀번호 BCrypt 검증
	     *
	     * 클럽 해체 / 팀장 권한 양도 등 중요한 작업 직전에
	     * 팀장 본인 확인용으로 사용합니다.
	     *
	     * @param userNum     로그인 사용자 번호
	     * @param rawPassword 폼에서 입력한 평문 비밀번호
	     * @return true = 비밀번호 일치 + 계정 정상(status=1)
	     */
	    public boolean verifyPassword(int userNum, String rawPassword) throws Exception {
	        Connection conn = null;
	        PreparedStatement pstmt = null;
	        ResultSet rs = null;
	 
	        try {
	            conn = DBUtil.getConnection();
	 
	            String sql =
	                "SELECT passwd, status " +
	                "  FROM users " +
	                " WHERE user_num = ?";
	 
	            pstmt = conn.prepareStatement(sql);
	            pstmt.setInt(1, userNum);
	            rs = pstmt.executeQuery();
	 
	            if (!rs.next()) {
	                return false;  // 존재하지 않는 계정
	            }
	 
	            String hashed = rs.getString("passwd");
	            int    status  = rs.getInt("status");
	 
	            // 계정 정지·탈퇴 상태면 비밀번호가 맞아도 false
	            if (status != 1) {
	                return false;
	            }
	 
	            // BCrypt 검증 (예외 발생 시 해시 형식 이상 → false 처리)
	            try {
	                return BCrypt.checkpw(rawPassword, hashed);
	            } catch (IllegalArgumentException e) {
	                return false;
	            }
	 
	        } finally {
	            DBUtil.executeClose(rs, pstmt, conn);
	        }
	    }
		
		
		//전체 유저 가져오기(심판, 정지, 관리자 제외)
		
		public int getTotalPlayer() throws Exception
		{
			int total = 0;
			Connection conn = null;
			PreparedStatement pstmt = null;
			ResultSet rs = null;
			String sql = null;
			
			try
			{
				conn = DBUtil.getConnection();
				sql = "select count(*) from users where role not in (3,9) and status != 3";
				pstmt = conn.prepareStatement(sql);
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
		
} 