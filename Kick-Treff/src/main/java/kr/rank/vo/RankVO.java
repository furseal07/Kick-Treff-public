package kr.rank.vo;

/**
 * 랭킹 페이지 전용 VO
 * 개인 랭킹과 팀 랭킹을 한 화면에서 함께 사용하기 위한 공통 VO
 */
public class RankVO {
	private int rank;

	// 개인 랭킹
	private int userNum;
	private String nickname;
	private String profileImage;
	private String clubName;

	// 팀 랭킹
	private int clubNum;
	private String clubPhoto;
	private String region;
	private int memberCount;

	// 공통 스탯
	private int tierScore;
	private String tierLabel;
	private String tierClassName;
	private int playedCount;
	private int goalCount;
	private int assistCount;
	private int attackPoint;
	private int momCount;
	private int mannerScore;

	// 팀 스탯
	private int winCount;
	private int drawCount;
	private int loseCount;
	private int goalAgainst;
	private int teamScore;
	private double winRate;
	private double avgGoal;

	// 현재 선택된 지표 표시용
	private double metricValue;
	private double average;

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

	public String getNickname() {
		return nickname;
	}

	public void setNickname(String nickname) {
		this.nickname = nickname;
	}

	public String getProfileImage() {
		return profileImage;
	}

	public void setProfileImage(String profileImage) {
		this.profileImage = profileImage;
	}

	public String getClubName() {
		return clubName;
	}

	public void setClubName(String clubName) {
		this.clubName = clubName;
	}

	public int getClubNum() {
		return clubNum;
	}

	public void setClubNum(int clubNum) {
		this.clubNum = clubNum;
	}

	public String getClubPhoto() {
		return clubPhoto;
	}

	public void setClubPhoto(String clubPhoto) {
		this.clubPhoto = clubPhoto;
	}

	public String getRegion() {
		return region;
	}

	public void setRegion(String region) {
		this.region = region;
	}

	public int getMemberCount() {
		return memberCount;
	}

	public void setMemberCount(int memberCount) {
		this.memberCount = memberCount;
	}

	public int getTierScore() {
		return tierScore;
	}

	public void setTierScore(int tierScore) {
		this.tierScore = tierScore;

		if (tierScore >= 300) {
			this.tierLabel = "DIAMOND";
			this.tierClassName = "diamond";
		} else if (tierScore >= 100) {
			this.tierLabel = "PLATINUM";
			this.tierClassName = "platinum";
		} else if (tierScore >= 16) {
			this.tierLabel = "GOLD";
			this.tierClassName = "gold";
		} else if (tierScore >= 6) {
			this.tierLabel = "SILVER";
			this.tierClassName = "silver";
		} else if (tierScore > 0) {
			this.tierLabel = "BRONZE";
			this.tierClassName = "bronze";
		} else {
			this.tierLabel = "UNRANKED";
			this.tierClassName = "unranked";
		}
	}

	public String getTierLabel() {
		return tierLabel;
	}

	public String getTierClassName() {
		return tierClassName;
	}

	public int getPlayedCount() {
		return playedCount;
	}

	public void setPlayedCount(int playedCount) {
		this.playedCount = playedCount;
	}

	public int getGoalCount() {
		return goalCount;
	}

	public void setGoalCount(int goalCount) {
		this.goalCount = goalCount;
	}

	public int getAssistCount() {
		return assistCount;
	}

	public void setAssistCount(int assistCount) {
		this.assistCount = assistCount;
	}

	public int getAttackPoint() {
		return attackPoint;
	}

	public void setAttackPoint(int attackPoint) {
		this.attackPoint = attackPoint;
	}

	public int getMomCount() {
		return momCount;
	}

	public void setMomCount(int momCount) {
		this.momCount = momCount;
	}

	public int getMannerScore() {
		return mannerScore;
	}

	public void setMannerScore(int mannerScore) {
		this.mannerScore = mannerScore;
	}

	public int getWinCount() {
		return winCount;
	}

	public void setWinCount(int winCount) {
		this.winCount = winCount;
	}

	public int getDrawCount() {
		return drawCount;
	}

	public void setDrawCount(int drawCount) {
		this.drawCount = drawCount;
	}

	public int getLoseCount() {
		return loseCount;
	}

	public void setLoseCount(int loseCount) {
		this.loseCount = loseCount;
	}

	public int getGoalAgainst() {
		return goalAgainst;
	}

	public void setGoalAgainst(int goalAgainst) {
		this.goalAgainst = goalAgainst;
	}

	public int getTeamScore() {
		return teamScore;
	}

	public void setTeamScore(int teamScore) {
		this.teamScore = teamScore;
	}

	public double getWinRate() {
		return winRate;
	}

	public void setWinRate(double winRate) {
		this.winRate = winRate;
	}

	public double getAvgGoal() {
		return avgGoal;
	}

	public void setAvgGoal(double avgGoal) {
		this.avgGoal = avgGoal;
	}

	public double getMetricValue() {
		return metricValue;
	}

	public void setMetricValue(double metricValue) {
		this.metricValue = metricValue;
	}

	public double getAverage() {
		return average;
	}

	public void setAverage(double average) {
		this.average = average;
	}

	public String getInitial() {
		if (nickname != null && !nickname.trim().isEmpty()) {
			return nickname.substring(0, 1);
		}

		if (clubName != null && !clubName.trim().isEmpty()) {
			return clubName.substring(0, 1);
		}

		return "?";
	}
}