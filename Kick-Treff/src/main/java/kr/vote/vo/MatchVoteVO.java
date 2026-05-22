package kr.vote.vo;

public class MatchVoteVO {
	private long user_num;
	private String name;
	private String profile_image;
	private String club_name;
	private String club_photo;
	private int vote_count;
	
	
	public long getUser_num() {
		return user_num;
	}
	public void setUser_num(long user_num) {
		this.user_num = user_num;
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
	public int getVote_count() {
		return vote_count;
	}
	public void setVote_count(int vote_count) {
		this.vote_count = vote_count;
	}
	
	
	
}
