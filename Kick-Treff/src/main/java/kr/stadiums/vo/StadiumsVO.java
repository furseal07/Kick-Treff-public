package kr.stadiums.vo;

import java.sql.Date;

public class StadiumsVO {
	private long stadium_num;
	private String name;		//구장 이름
	private String address;		//구장 주소
	private String photo;		
	private int status;
	private String descri;
	private String phone;
	private int s_type;
	private int open_time;
	private int close_time;
	private int fee;
	private long user_num;		//심판 고유 번호
	
	
	//예약
	private long res_num;		//예약 번호
	private long user_res_num;	//예약한 팀장 번호
	private Date res_date;		//예약한 날짜
	private String res_time;	//예약한 시간
	
	
	
	
	public long getRes_num() {
		return res_num;
	}
	public void setRes_num(long res_num) {
		this.res_num = res_num;
	}
	public long getUser_res_num() {
		return user_res_num;
	}
	public void setUser_res_num(long user_res_num) {
		this.user_res_num = user_res_num;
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
	public long getStadium_num() {
		return stadium_num;
	}
	public void setStadium_num(long stadium_num) {
		this.stadium_num = stadium_num;
	}
	public String getName() {
		return name;
	}
	public void setName(String name) {
		this.name = name;
	}
	public String getAddress() {
		return address;
	}
	public void setAddress(String address) {
		this.address = address;
	}
	public String getPhoto() {
		return photo;
	}
	public void setPhoto(String photo) {
		this.photo = photo;
	}
	public int getStatus() {
		return status;
	}
	public void setStatus(int stats) {
		this.status = stats;
	}
	public String getDescri() {
		return descri;
	}
	public void setDescri(String descri) {
		this.descri = descri;
	}
	public String getPhone() {
		return phone;
	}
	public void setPhone(String phone) {
		this.phone = phone;
	}
	public int getS_type() {
		return s_type;
	}
	public void setS_type(int s_type) {
		this.s_type = s_type;
	}
	public int getOpen_time() {
		return open_time;
	}
	public void setOpen_time(int open_time) {
		this.open_time = open_time;
	}
	public int getClose_time() {
		return close_time;
	}
	public void setClose_time(int close_time) {
		this.close_time = close_time;
	}
	public int getFee() {
		return fee;
	}
	public void setFee(int fee) {
		this.fee = fee;
	}
	public long getUser_num() {
		return user_num;
	}
	public void setUser_num(long user_num) {
		this.user_num = user_num;
	}
	
	
	
}
