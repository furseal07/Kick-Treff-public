package kr.users.vo;

import java.sql.Date;
import org.mindrot.jbcrypt.BCrypt;

public class UsersVO {
	private Long user_num;
	private String login_id;
	private String passwd;
	private String name;
	private String nickname;
	private String email;
	private String phone;
	private int gender;
	private Date birth_date;
	private String zipcode;
	private String address_basic;
	private String address_detail;
	private String profile_image;
	private int role;
	private int status;
	private int tier_score;
	private int point_balance;
	private Date suspended_until;
	private Date last_login_at;
	private Date created_at;
	private Date Updated_at;
	
	//정상 상태와 일반/심판 계정의 비밀번호 일치 확인 메서드
	public boolean isCheckedPassword(String userPasswd) {
		//회원 상태(status) [ACTIVE =1/SUSPENDED = 2/DELETED =3]
		//Role Code: 권한(role)[1=일반/3=심판/9=관리자]
		System.out.println(status);
		if(BCrypt.checkpw(userPasswd, passwd) && status == 1) {
			return true;
		}
		return false;
	}

	
	public Long getUser_num() {
		return user_num;
	}
	public void setUser_num(Long user_num) {
		this.user_num = user_num;
	}
	public String getLogin_id() {
		return login_id;
	}
	public void setLogin_id(String login_id) {
		this.login_id = login_id;
	}
	public String getPasswd() {
		return passwd;
	}
	public void setPasswd(String passwd) {
		this.passwd = passwd;
	}
	public String getName() {
		return name;
	}
	public void setName(String name) {
		this.name = name;
	}
	public String getNickname() {
		return nickname;
	}
	public void setNickname(String nickname) {
		this.nickname = nickname;
	}
	public String getEmail() {
		return email;
	}
	public void setEmail(String email) {
		this.email = email;
	}
	public String getPhone() {
		return phone;
	}
	public void setPhone(String phone) {
		this.phone = phone;
	}
	public int getGender() {
		return gender;
	}
	public void setGender(int gender) {
		this.gender = gender;
	}
	public Date getBirth_date() {
		return birth_date;
	}
	public void setBirth_date(Date birth_date) {
		this.birth_date = birth_date;
	}
	public String getZipcode() {
		return zipcode;
	}
	public void setZipcode(String zipcode) {
		this.zipcode = zipcode;
	}
	public String getAddress_basic() {
		return address_basic;
	}
	public void setAddress_basic(String address_basic) {
		this.address_basic = address_basic;
	}
	public String getAddress_detail() {
		return address_detail;
	}
	public void setAddress_detail(String address_detail) {
		this.address_detail = address_detail;
	}
	public String getProfile_image() {
		return profile_image;
	}
	public void setProfile_image(String profile_image) {
		this.profile_image = profile_image;
	}
	public int getRole() {
		return role;
	}
	public void setRole(int role) {
		this.role = role;
	}
	public int getStatus() {
		return status;
	}
	public void setStatus(int status) {
		this.status = status;
	}
	public int getTier_score() {
		return tier_score;
	}
	public void setTier_score(int tier_score) {
		this.tier_score = tier_score;
	}
	public int getPoint_balance() {
		return point_balance;
	}
	public void setPoint_balance(int point_balance) {
		this.point_balance = point_balance;
	}
	public Date getSuspended_until() {
		return suspended_until;
	}
	public void setSuspended_until(Date suspended_until) {
		this.suspended_until = suspended_until;
	}
	public Date getLast_login_at() {
		return last_login_at;
	}
	public void setLast_login_at(Date last_login_at) {
		this.last_login_at = last_login_at;
	}
	public Date getCreated_at() {
		return created_at;
	}
	public void setCreated_at(Date created_at) {
		this.created_at = created_at;
	}
	public Date getUpdated_at() {
		return Updated_at;
	}
	public void setUpdated_at(Date updated_at) {
		Updated_at = updated_at;
	}
	
	
}
  