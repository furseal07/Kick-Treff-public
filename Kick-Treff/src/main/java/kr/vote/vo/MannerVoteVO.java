package kr.vote.vo;

import java.sql.Date;

public class MannerVoteVO {
	private long manner_id;
	private long match_num;
	private long voter_id;
	private long target_user_id;
	private Date created_at;
	
	
	public long getManner_id() {
		return manner_id;
	}
	public void setManner_id(long manner_id) {
		this.manner_id = manner_id;
	}
	public long getMatch_num() {
		return match_num;
	}
	public void setMatch_num(long match_num) {
		this.match_num = match_num;
	}
	public long getVoter_id() {
		return voter_id;
	}
	public void setVoter_id(long voter_id) {
		this.voter_id = voter_id;
	}
	public long getTarget_user_id() {
		return target_user_id;
	}
	public void setTarget_user_id(long target_user_id) {
		this.target_user_id = target_user_id;
	}
	public Date getCreated_at() {
		return created_at;
	}
	public void setCreated_at(Date created_at) {
		this.created_at = created_at;
	}
	
	
}
