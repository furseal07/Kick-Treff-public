package kr.match.vo;

public class MatchAttendanceVO {
	private long roster_num;
	private long match_num;
	private long club_num;
	private long user_num;
	private int status;		//미응답 신청 취소
	
	private String nickname;		//유저 닉네임
	private String profile_image;	//유저 사진
	
	
	public long getRoster_num() {
		return roster_num;
	}
	public void setRoster_num(long roster_num) {
		this.roster_num = roster_num;
	}
	public long getMatch_num() {
		return match_num;
	}
	public void setMatch_num(long match_num) {
		this.match_num = match_num;
	}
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
	public int getStatus() {
		return status;
	}
	public void setStatus(int status) {
		this.status = status;
	}
	public String getNickname() {
		return nickname;
	}
	public void setNickname(String nickname) {
		this.nickname = nickname;
	}
	public String getProfile_image() {
		return profile_image;
	}
	public void setProfile_image(String profile_image) {
		this.profile_image = profile_image;
	}
	
	
	
}
