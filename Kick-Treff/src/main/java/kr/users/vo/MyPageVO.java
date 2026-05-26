package kr.users.vo;

import java.util.Date;

/**
 * 사용자 마이페이지 프로필/요약 데이터 VO
 */
public class MyPageVO {
    private int userNum;
    private String loginId;
    private String name;
    private String nickname;
    private String email;
    private String phone;
    private int gender;
    private String genderLabel;
    private Date birthDate;
    private String zipcode;
    private String addressBasic;
    private String addressDetail;
    private String profileImage;
    private int role;
    private String roleLabel;
    private int status;
    private String statusLabel;
    private int tierScore;
    private String tierLabel;
    private int pointBalance;
    private Date createdAt;

    private String primaryPosition;
    private String subPositionText;

    private Integer clubNum;
    private String clubName;
    private String clubRegion;
    private String clubPhoto;
    private String clubRoleLabel;

    private int playedCount;
    private int winCount;
    private int drawCount;
    private int loseCount;
    private int winRate;
    private int goalCount;
    private int assistCount;
    private int momCount;
    private int mannerScore;

    public int getUserNum() {
        return userNum;
    }

    public void setUserNum(int userNum) {
        this.userNum = userNum;
    }

    public String getLoginId() {
        return loginId;
    }

    public void setLoginId(String loginId) {
        this.loginId = loginId;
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

    public String getGenderLabel() {
        return genderLabel;
    }

    public void setGenderLabel(String genderLabel) {
        this.genderLabel = genderLabel;
    }

    public Date getBirthDate() {
        return birthDate;
    }

    public void setBirthDate(Date birthDate) {
        this.birthDate = birthDate;
    }

    public String getZipcode() {
        return zipcode;
    }

    public void setZipcode(String zipcode) {
        this.zipcode = zipcode;
    }

    public String getAddressBasic() {
        return addressBasic;
    }

    public void setAddressBasic(String addressBasic) {
        this.addressBasic = addressBasic;
    }

    public String getAddressDetail() {
        return addressDetail;
    }

    public void setAddressDetail(String addressDetail) {
        this.addressDetail = addressDetail;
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

    public String getRoleLabel() {
        return roleLabel;
    }

    public void setRoleLabel(String roleLabel) {
        this.roleLabel = roleLabel;
    }

    public int getStatus() {
        return status;
    }

    public void setStatus(int status) {
        this.status = status;
    }

    public String getStatusLabel() {
        return statusLabel;
    }

    public void setStatusLabel(String statusLabel) {
        this.statusLabel = statusLabel;
    }

    public int getTierScore() {
        return tierScore;
    }

    public void setTierScore(int tierScore) {
        this.tierScore = tierScore;
    }

    public String getTierLabel() {
        return tierLabel;
    }

    public void setTierLabel(String tierLabel) {
        this.tierLabel = tierLabel;
    }

    public int getPointBalance() {
        return pointBalance;
    }

    public void setPointBalance(int pointBalance) {
        this.pointBalance = pointBalance;
    }

    public Date getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Date createdAt) {
        this.createdAt = createdAt;
    }

    public String getPrimaryPosition() {
        return primaryPosition;
    }

    public void setPrimaryPosition(String primaryPosition) {
        this.primaryPosition = primaryPosition;
    }

    public String getSubPositionText() {
        return subPositionText;
    }

    public void setSubPositionText(String subPositionText) {
        this.subPositionText = subPositionText;
    }

    public Integer getClubNum() {
        return clubNum;
    }

    public void setClubNum(Integer clubNum) {
        this.clubNum = clubNum;
    }

    public String getClubName() {
        return clubName;
    }

    public void setClubName(String clubName) {
        this.clubName = clubName;
    }

    public String getClubRegion() {
        return clubRegion;
    }

    public void setClubRegion(String clubRegion) {
        this.clubRegion = clubRegion;
    }

    public String getClubRoleLabel() {
        return clubRoleLabel;
    }

    public void setClubRoleLabel(String clubRoleLabel) {
        this.clubRoleLabel = clubRoleLabel;
    }

    public int getPlayedCount() {
        return playedCount;
    }

    public void setPlayedCount(int playedCount) {
        this.playedCount = playedCount;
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

    public int getWinRate() {
        return winRate;
    }

    public void setWinRate(int winRate) {
        this.winRate = winRate;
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

	public String getClubPhoto() {
		return clubPhoto;
	}

	public void setClubPhoto(String clubPhoto) {
		this.clubPhoto = clubPhoto;
	}
    
    
}
