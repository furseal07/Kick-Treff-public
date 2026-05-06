package kr.team.vo;

import java.sql.Date;
 
public class ClubVO {

    private int clubNum;
    private int userNum;
    private String name;
    private String region;
    private int tierScore;
    private String descri;
    private int maxNumber;
    private Date createdAt;
    private String photo;
    private int status; 
    private Date updatedAt;

    // 화면 출력용 확장 필드 
    private String leaderNickname;
    private int memberCount;

    public int getClubNum() {
        return clubNum;
    }

    public void setClubNum(int clubNum) {
        this.clubNum = clubNum;
    }

    public int getUserNum() {
        return userNum;
    }

    public void setUserNum(int userNum) {
        this.userNum = userNum;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

	public String getRegion() {
		return region;
	}

	public void setRegion(String region) {
		this.region = region;
	}

	public int getTierScore() {
		return tierScore;
	}

	public void setTierScore(int tierScore) {
		this.tierScore = tierScore;
	}

	public String getDescri() {
		return descri;
	}

	public void setDescri(String descri) {
		this.descri = descri;
	}

	public int getMaxNumber() {
		return maxNumber;
	}

	public void setMaxNumber(int maxNumber) {
		this.maxNumber = maxNumber;
	}

	public Date getCreatedAt() {
		return createdAt;
	}

	public void setCreatedAt(Date createdAt) {
		this.createdAt = createdAt;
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

	public void setStatus(int status) {
		this.status = status;
	}

	public Date getUpdatedAt() {
		return updatedAt;
	}

	public void setUpdatedAt(Date updatedAt) {
		this.updatedAt = updatedAt;
	}

	public String getLeaderNickname() {
		return leaderNickname;
	}

	public void setLeaderNickname(String leaderNickname) {
		this.leaderNickname = leaderNickname;
	}

	public int getMemberCount() {
		return memberCount;
	}

	public void setMemberCount(int memberCount) {
		this.memberCount = memberCount;
	}
}