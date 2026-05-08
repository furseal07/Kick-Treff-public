package kr.stadiums.vo;

import java.sql.Date;

public class Stadium_ReservationsVO {
	private long res_num;
	private long stadium_num;
	private long user_num;		//예약한 유저
	private Date res_date;
	private String res_time;
	private int status;
	private long ref_num;
	
	
	public long getRes_num() {
		return res_num;
	}
	public void setRes_num(long res_num) {
		this.res_num = res_num;
	}
	public long getStadium_num() {
		return stadium_num;
	}
	public void setStadium_num(long stadium_num) {
		this.stadium_num = stadium_num;
	}
	public long getUser_num() {
		return user_num;
	}
	public void setUser_num(long user_num) {
		this.user_num = user_num;
	}
	public Date getRes_date() {
		return res_date;
	}
	public void setRes_date(Date res_date) {
		this.res_date = res_date;
	}
	public String getRes_time() {
		return res_time;
	}
	public void setRes_time(String res_time) {
		this.res_time = res_time;
	}
	public int getStatus() {
		return status;
	}
	public void setStatus(int status) {
		this.status = status;
	}
	public long getRef_num() {
		return ref_num;
	}
	public void setRef_num(long ref_num) {
		this.ref_num = ref_num;
	}
	
	
	
}
