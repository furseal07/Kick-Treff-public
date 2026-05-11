package kr.team.vo;

import java.sql.Date;

public class ClubMembersVO {
	private long club_num;
	private long user_num;
	private Date created_at;
	private int status;
	private int role;
	
	
	public long getClub_num() {
		return club_num;
	}
	public void setClub_num(long club_num) {
		this.club_num = club_num;
	}
	public long getUser_num() {
		return user_num;
	}
	public void setUser_num(long user_num) {
		this.user_num = user_num;
	}
	public Date getCreated_at() {
		return created_at;
	}
	public void setCreated_at(Date created_at) {
		this.created_at = created_at;
	}
	public int getStatus() {
		return status;
	}
	public void setStatus(int status) {
		this.status = status;
	}
	public int getRole() {
		return role;
	}
	public void setRole(int role) {
		this.role = role;
	}
	
	
}
