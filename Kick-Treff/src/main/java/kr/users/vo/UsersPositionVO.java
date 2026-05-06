package kr.users.vo;

import java.sql.Date;

public class UsersPositionVO 
{
	private long position_num;
	private long user_num;
	private int position;
	private int is_primary;
	private Date created_at;
	public long getPosition_num() {
		return position_num;
	}
	public void setPosition_num(long position_num) {
		this.position_num = position_num;
	}
	public long getUser_num() {
		return user_num;
	}
	public void setUser_num(long user_num) {
		this.user_num = user_num;
	}
	public int getPosition() {
		return position;
	}
	public void setPosition(int position) {
		this.position = position;
	}
	public int getIs_primary() {
		return is_primary;
	}
	public void setIs_primary(int is_primary) {
		this.is_primary = is_primary;
	}
	public Date getCreated_at() {
		return created_at;
	}
	public void setCreated_at(Date created_at) {
		this.created_at = created_at;
	}
	
	
}
  