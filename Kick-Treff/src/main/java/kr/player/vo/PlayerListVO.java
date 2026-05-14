package kr.player.vo;

import java.util.Date;

/**
 * 선수 찾기 목록 화면용 VO
 *
 * USERS + USERS_POSITIONS + CLUBS_MEMBERS + CLUBS 조회 결과를 담는다.
 */
public class PlayerListVO {

    private int userNum;
    private String loginId;
    private String nickname;
    private String profileImage;

    // 권한/상태
    private int role;
    private int status;

    // 포지션
    private String primaryPosition;
    private String subPositions;

    // 티어
    private int tierScore;
    private String tierLabel;
    private String tierClassName;

    // 소속 클럽
    private int clubNum;
    private String clubName;
    private String clubPhoto;
    private int clubRole;
    private Date clubJoinedAt;
    private String clubJoinedLabel;

    // 간단 스탯
    private int matchCount;
    private int goalCount;
    private int assistCount;
    private int momCount;
    private int mannerScore;

    // 최근 활동 라벨
    private String createdAtLabel;
    private String lastLoginLabel;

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

    public int getStatus() {
        return status;
    }

    public void setStatus(int status) {
        this.status = status;
    }

    public String getPrimaryPosition() {
        return primaryPosition;
    }

    public void setPrimaryPosition(String primaryPosition) {
        this.primaryPosition = primaryPosition;
    }

    public String getSubPositions() {
        return subPositions;
    }

    public void setSubPositions(String subPositions) {
        this.subPositions = subPositions;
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

    public String getTierClassName() {
        return tierClassName;
    }

    public void setTierClassName(String tierClassName) {
        this.tierClassName = tierClassName;
    }

    public int getClubNum() {
        return clubNum;
    }

    public void setClubNum(int clubNum) {
        this.clubNum = clubNum;
    }

    public String getClubName() {
        return clubName;
    }

    public void setClubName(String clubName) {
        this.clubName = clubName;
    }

    public String getClubPhoto() {
        return clubPhoto;
    }

    public void setClubPhoto(String clubPhoto) {
        this.clubPhoto = clubPhoto;
    }

    public int getClubRole() {
        return clubRole;
    }

    public void setClubRole(int clubRole) {
        this.clubRole = clubRole;
    }

    public Date getClubJoinedAt() {
        return clubJoinedAt;
    }

    public void setClubJoinedAt(Date clubJoinedAt) {
        this.clubJoinedAt = clubJoinedAt;
    }

    public String getClubJoinedLabel() {
        return clubJoinedLabel;
    }

    public void setClubJoinedLabel(String clubJoinedLabel) {
        this.clubJoinedLabel = clubJoinedLabel;
    }

    public int getMatchCount() {
        return matchCount;
    }

    public void setMatchCount(int matchCount) {
        this.matchCount = matchCount;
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

    public String getCreatedAtLabel() {
        return createdAtLabel;
    }

    public void setCreatedAtLabel(String createdAtLabel) {
        this.createdAtLabel = createdAtLabel;
    }

    public String getLastLoginLabel() {
        return lastLoginLabel;
    }

    public void setLastLoginLabel(String lastLoginLabel) {
        this.lastLoginLabel = lastLoginLabel;
    }

    /**
     * 프로필 이미지가 없을 때 기본 아바타에 표시할 첫 글자
     */
    public String getInitial() {
        if (nickname == null || nickname.trim().length() == 0) {
            return "U";
        }

        return nickname.trim().substring(0, 1);
    }

    /**
     * 소속 클럽 여부
     */
    public boolean isHasClub() {
        return clubNum > 0;
    }

    /**
     * 클럽장 여부
     */
    public boolean isClubLeader() {
        return clubRole == 1;
    }

    /**
     * 채팅 가능 대상 여부
     *
     * role:
     * 1 = 일반 사용자
     * 3 = 심판
     * 9 = 관리자
     *
     * status:
     * 1 = ACTIVE
     */
    public boolean isChatAvailable() {
        return status == 1 && role != 3 && role != 9;
    }

    /**
     * 부 포지션이 있는지 여부
     */
    public boolean isHasSubPositions() {
        return subPositions != null && subPositions.trim().length() > 0;
    }

    /**
     * 표시용 포지션 문자열
     */
    public String getPositionText() {
        String primary = primaryPosition;

        if (primary == null || primary.trim().length() == 0) {
            primary = "미설정";
        }

        if (isHasSubPositions()) {
            return primary + " · " + subPositions;
        }

        return primary;
    }

    /**
     * 티어 표시값 기본 처리
     */
    public String getDisplayTierLabel() {
        if (tierLabel == null || tierLabel.trim().length() == 0) {
            return "미배치";
        }

        return tierLabel;
    }

    /**
     * 클럽명 기본 처리
     */
    public String getDisplayClubName() {
        if (clubName == null || clubName.trim().length() == 0) {
            return "무소속";
        }

        return clubName;
    }
}