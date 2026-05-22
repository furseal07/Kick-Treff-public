package kr.vote.vo;

import java.sql.Date;

public class MomVoteVO {
	private long vote_id;
	private long match_num;
	private long user_num;
	private long target_user_num;
	private Date created_at;
	
	
	public long getVote_id() {
		return vote_id;
	}
	public void setVote_id(long vote_id) {
		this.vote_id = vote_id;
	}
	public long getMatch_num() {
		return match_num;
	}
	public void setMatch_num(long match_num) {
		this.match_num = match_num;
	}
	public long getUser_num() {
		return user_num;
	}
	public void setUser_num(long user_num) {
		this.user_num = user_num;
	}
	public long getTarget_user_num() {
		return target_user_num;
	}
	public void setTarget_user_num(long target_user_num) {
		this.target_user_num = target_user_num;
	}
	public Date getCreated_at() {
		return created_at;
	}
	public void setCreated_at(Date created_at) {
		this.created_at = created_at;
	}
	
	
	
}
