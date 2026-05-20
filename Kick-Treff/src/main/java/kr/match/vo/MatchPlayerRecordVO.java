package kr.match.vo;

import java.sql.Date;

public class MatchPlayerRecordVO {
	private long record_num;
	private long match_num;
	private long user_num;
	private int goal;
	private int assist;
	private Date created_at;
	private int yellow_cards;
	private int red_cards;
	
	private String name;
	private String profile_image;
	private String club_name;
	private String club_photo;
	
	
	public long getRecord_num() {
		return record_num;
	}
	public void setRecord_num(long record_num) {
		this.record_num = record_num;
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
	public int getGoal() {
		return goal;
	}
	public void setGoal(int goal) {
		this.goal = goal;
	}
	public int getAssist() {
		return assist;
	}
	public void setAssist(int assist) {
		this.assist = assist;
	}
	public Date getCreated_at() {
		return created_at;
	}
	public void setCreated_at(Date created_at) {
		this.created_at = created_at;
	}
	public int getYellow_cards() {
		return yellow_cards;
	}
	public void setYellow_cards(int yello_cards) {
		this.yellow_cards = yello_cards;
	}
	public int getRed_cards() {
		return red_cards;
	}
	public void setRed_cards(int red_cards) {
		this.red_cards = red_cards;
	}
	public String getName() {
		return name;
	}
	public void setName(String name) {
		this.name = name;
	}
	public String getProfile_image() {
		return profile_image;
	}
	public void setProfile_image(String profile_image) {
		this.profile_image = profile_image;
	}
	public String getClub_name() {
		return club_name;
	}
	public void setClub_name(String club_name) {
		this.club_name = club_name;
	}
	public String getClub_photo() {
		return club_photo;
	}
	public void setClub_photo(String club_photo) {
		this.club_photo = club_photo;
	}
	
	
}
