package kr.record.vo;

public class RecordVO {
	private int userNum;
	private int clubNum;
	private String nickName;
	private String clubName;
	private int totalGoal;
	private int rank;
	private int mom_score;
	private int assist_score;
	private int manner_score;
	private String region;
	
	
	
	
	public int getClubNum() {
		return clubNum;
	}
	public void setClubNum(int clubNum) {
		this.clubNum = clubNum;
	}
	public String getRegion() {
		return region;
	}
	public void setRegion(String region) {
		this.region = region;
	}
	public int getAssist_score() {
		return assist_score;
	}
	public void setAssist_score(int assist_score) {
		this.assist_score = assist_score;
	}
	public String getNickName() {
		return nickName;
	}
	public void setNickName(String nickName) {
		this.nickName = nickName;
	}
	public int getRank() {
		return rank;
	}
	public void setRank(int rank) {
		this.rank = rank;
	}
	public int getUserNum() {
		return userNum;
	}
	public void setUserNum(int userNum) {
		this.userNum = userNum;
	}

	public int getMom_score() {
		return mom_score;
	}
	public void setMom_score(int mom_score) {
		this.mom_score = mom_score;
	}
	public String getClubName() {
		return clubName;
	}
	public void setClubName(String clubName) {
		this.clubName = clubName;
	}

	public int getTotalGoal() {
		return totalGoal;
	}
	public void setTotalGoal(int totalGoal) {
		this.totalGoal = totalGoal;
	}
	public int getManner_score() {
		return manner_score;
	}
	public void setManner_score(int manner_score) {
		this.manner_score = manner_score;
	}
	
}
