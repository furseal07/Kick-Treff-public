package kr.team.vo;

public class ClubMemberBriefVO {

    private int userNum;
    private String nickname;
    private String profileImage;
    private int role;
    private int tierScore;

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

    public int getRole() {
        return role;
    }

    public void setRole(int role) {
        this.role = role;
    }

	public int getTierScore() {
		return tierScore;
	}

	public void setTierScore(int tierScore) {
		this.tierScore = tierScore;
	}
    
    
}