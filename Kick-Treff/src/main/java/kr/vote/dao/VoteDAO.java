package kr.vote.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.util.DBUtil;
import kr.vote.vo.MatchVoteVO;
import kr.vote.vo.MomVoteVO;

public class VoteDAO {
	private static VoteDAO instance = new VoteDAO();
	
	public static VoteDAO getInstance() {
		return instance;
	}
	
	private VoteDAO() {}
	
	//MOM 투표 대상 조회 - 전체 참가자
	public List<MatchVoteVO> getMomVoteTargetList(long match_num, long voter_num) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		List<MatchVoteVO> list = null;
		String sql = null;
		
		try {
			conn = DBUtil.getConnection();
			
			sql = """
					select 
						a.user_num,
						u.nickname as name, u.profile_image,
						c.name as club_name, c.photo as club_photo
					from match_attendance a
					join users u on a.user_num = u.user_num
					join clubs c on a.club_num = c.club_num
					where a.match_num = ?
						and a.status = 2
						and a.user_num != ?
					order by a.club_num asc,u.nickname asc
					""";
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, match_num);
			pstmt.setLong(2, voter_num);
			
			rs = pstmt.executeQuery();
			list = new ArrayList<MatchVoteVO>();
			while(rs.next()) {
				MatchVoteVO vo = new MatchVoteVO();

	            vo.setUser_num(rs.getLong("user_num"));
	            vo.setName(rs.getString("name"));
	            vo.setProfile_image(rs.getString("profile_image"));
	            vo.setClub_name(rs.getString("club_name"));
	            vo.setClub_photo(rs.getString("club_photo"));
	            
	            list.add(vo);
			}
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(rs, pstmt, conn);
		}
		return list;
	}
	
	//매너 투표 대상 조회 - 상대팀 참가자만
	public List<MatchVoteVO> getMannerVoteTargetList(long match_num, long voter_num) throws Exception{
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		List<MatchVoteVO> list = null;
		String sql = null;
		
		try {
			conn = DBUtil.getConnection();
			
			sql = """
					select
						target.user_num,
						u.nickname as name, u.profile_image,
						c.name as club_name, c.photo as club_photo
					from match_attendance target
					join users u on target.user_num = u.user_num
					join clubs c on target.club_num = c.club_num
					where target.match_num = ?
						and target.status = 2
						and target.club_num <> (
							select voter.club_num
							from match_attendance voter
							where voter.match_num = ?
							and voter.user_num = ?
							and voter.status = 2
						)
					order by target.club_num asc, u.nickname asc
					""";
			
			pstmt = conn.prepareStatement(sql);
			pstmt.setLong(1, match_num);
			pstmt.setLong(2, match_num);
			pstmt.setLong(3, voter_num);
			
			rs = pstmt.executeQuery();
			list = new ArrayList<MatchVoteVO>();
			
			while(rs.next()) {
				MatchVoteVO vo = new MatchVoteVO();

	            vo.setUser_num(rs.getLong("user_num"));
	            vo.setName(rs.getString("name"));
	            vo.setProfile_image(rs.getString("profile_image"));
	            vo.setClub_name(rs.getString("club_name"));
	            vo.setClub_photo(rs.getString("club_photo"));

	            list.add(vo);
			}
		}catch(Exception e) {
			throw new Exception(e);
		}finally {
			DBUtil.executeClose(rs, pstmt, conn);
		}
		return list;
	}
	
	// 해당 경기 참가자인지 확인
	public boolean isMatchParticipant(long match_num, long user_num) throws Exception {
	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;
	    String sql = null;
	    boolean result = false;

	    try {
	        conn = DBUtil.getConnection();

	        sql = """
	            SELECT COUNT(*)
	            FROM match_attendance
	            WHERE match_num = ?
	              AND user_num = ?
	              AND status = 2
	            """;

	        pstmt = conn.prepareStatement(sql);
	        pstmt.setLong(1, match_num);
	        pstmt.setLong(2, user_num);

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
	
	
	// MOM 투표 여부 확인
	public boolean hasMomVoted(long match_num, long user_num) throws Exception {
	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;
	    String sql = null;
	    boolean result = false;

	    try {
	        conn = DBUtil.getConnection();

	        sql = """
	            SELECT COUNT(*)
	            FROM mom_votes
	            WHERE match_num = ?
	              AND user_num = ?
	            """;

	        pstmt = conn.prepareStatement(sql);
	        pstmt.setLong(1, match_num);
	        pstmt.setLong(2, user_num);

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
	
	// 매너 투표 여부 확인
	public boolean hasMannerVoted(long match_num, long voter_id) throws Exception {
	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;
	    String sql = null;
	    boolean result = false;

	    try {
	        conn = DBUtil.getConnection();

	        sql = """
	            SELECT COUNT(*)
	            FROM manner_votes
	            WHERE match_num = ?
	              AND voter_id = ?
	            """;

	        pstmt = conn.prepareStatement(sql);
	        pstmt.setLong(1, match_num);
	        pstmt.setLong(2, voter_id);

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
	
	
	// MOM 투표 결과 조회
	public List<MatchVoteVO> getMomVoteResultList(long match_num) throws Exception {
	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;
	    List<MatchVoteVO> list = null;
	    String sql = null;

	    try {
	        conn = DBUtil.getConnection();

	        sql = """
	            SELECT
	                v.target_user_num AS user_num,
	                u.nickname AS name,
	                u.profile_image,
	                c.name AS club_name,
	                c.photo AS club_photo,
	                COUNT(*) AS vote_count
	            FROM mom_votes v
	            JOIN users u ON v.target_user_num = u.user_num
	            JOIN match_attendance a
	                 ON v.match_num = a.match_num
	                AND v.target_user_num = a.user_num
	            JOIN clubs c ON a.club_num = c.club_num
	            WHERE v.match_num = ?
	            GROUP BY
	                v.target_user_num,
	                u.nickname,
	                u.profile_image,
	                c.name,
	                c.photo
	            ORDER BY vote_count DESC, u.nickname ASC
	            """;

	        pstmt = conn.prepareStatement(sql);
	        pstmt.setLong(1, match_num);

	        rs = pstmt.executeQuery();
	        list = new ArrayList<MatchVoteVO>();

	        while (rs.next()) {
	            MatchVoteVO vo = new MatchVoteVO();

	            vo.setUser_num(rs.getLong("user_num"));
	            vo.setName(rs.getString("name"));
	            vo.setProfile_image(rs.getString("profile_image"));
	            vo.setClub_name(rs.getString("club_name"));
	            vo.setClub_photo(rs.getString("club_photo"));
	            vo.setVote_count(rs.getInt("vote_count"));

	            list.add(vo);
	        }

	    } catch (Exception e) {
	        throw new Exception(e);
	    } finally {
	        DBUtil.executeClose(rs, pstmt, conn);
	    }

	    return list;
	}
	
	
	// 매너 투표 결과 조회
	public List<MatchVoteVO> getMannerVoteResultList(long match_num) throws Exception {
	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    ResultSet rs = null;
	    List<MatchVoteVO> list = null;
	    String sql = null;

	    try {
	        conn = DBUtil.getConnection();

	        sql = """
	            SELECT
	                v.target_user_id AS user_num,
	                u.nickname AS name,
	                u.profile_image,
	                c.name AS club_name,
	                c.photo AS club_photo,
	                COUNT(*) AS vote_count
	            FROM manner_votes v
	            JOIN users u ON v.target_user_id = u.user_num
	            JOIN match_attendance a
	                 ON v.match_num = a.match_num
	                AND v.target_user_id = a.user_num
	            JOIN clubs c ON a.club_num = c.club_num
	            WHERE v.match_num = ?
	            GROUP BY
	                v.target_user_id,
	                u.nickname,
	                u.profile_image,
	                c.name,
	                c.photo
	            ORDER BY vote_count DESC, u.nickname ASC
	            """;

	        pstmt = conn.prepareStatement(sql);
	        pstmt.setLong(1, match_num);

	        rs = pstmt.executeQuery();
	        list = new ArrayList<MatchVoteVO>();

	        while (rs.next()) {
	            MatchVoteVO vo = new MatchVoteVO();

	            vo.setUser_num(rs.getLong("user_num"));
	            vo.setName(rs.getString("name"));
	            vo.setProfile_image(rs.getString("profile_image"));
	            vo.setClub_name(rs.getString("club_name"));
	            vo.setClub_photo(rs.getString("club_photo"));
	            vo.setVote_count(rs.getInt("vote_count"));

	            list.add(vo);
	        }

	    } catch (Exception e) {
	        throw new Exception(e);
	    } finally {
	        DBUtil.executeClose(rs, pstmt, conn);
	    }

	    return list;
	}
	
	
	// MOM 투표 저장
	public void insertMomVote(long match_num, long user_num, long target_user_num) throws Exception {
	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    String sql = null;

	    try {
	        conn = DBUtil.getConnection();

	        sql = """
	            INSERT INTO mom_votes
	                (vote_id, match_num, user_num, target_user_num, created_at)
	            VALUES
	                (mom_votes_seq.NEXTVAL, ?, ?, ?, SYSDATE)
	            """;

	        pstmt = conn.prepareStatement(sql);
	        pstmt.setLong(1, match_num);
	        pstmt.setLong(2, user_num);
	        pstmt.setLong(3, target_user_num);

	        pstmt.executeUpdate();

	    } catch (Exception e) {
	        throw new Exception(e);
	    } finally {
	        DBUtil.executeClose(null, pstmt, conn);
	    }
	}
	
	
	// 매너 투표 저장
	public void insertMannerVote(long match_num, long voter_id, long target_user_id) throws Exception {
	    Connection conn = null;
	    PreparedStatement pstmt = null;
	    String sql = null;

	    try {
	        conn = DBUtil.getConnection();

	        sql = """
	            INSERT INTO manner_votes
	                (manner_id, match_num, voter_id, target_user_id, created_at)
	            VALUES
	                (manner_votes_seq.NEXTVAL, ?, ?, ?, SYSDATE)
	            """;

	        pstmt = conn.prepareStatement(sql);
	        pstmt.setLong(1, match_num);
	        pstmt.setLong(2, voter_id);
	        pstmt.setLong(3, target_user_id);

	        pstmt.executeUpdate();

	    } catch (Exception e) {
	        throw new Exception(e);
	    } finally {
	        DBUtil.executeClose(null, pstmt, conn);
	    }
	}
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
}
