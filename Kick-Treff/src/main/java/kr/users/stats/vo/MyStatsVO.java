package kr.users.stats.vo;

/**
 * 마이페이지 개인 상세 스탯 VO
 */
public class MyStatsVO {
    private int userNum;
    private String loginId;
    private String nickname;
    private String profileImage;
    private int role;
    private int status;

    private int tierScore;
    private String tierLabel;
    private String tierClassName;

    private String primaryPosition;
    private String subPositionText;

    private Integer clubNum;
    private String clubName;

    private int playedCount;
    private int winCount;
    private int drawCount;
    private int loseCount;
    private double winRate;

    private int goalCount;
    private int assistCount;
    private int attackPoint;
    private int momCount;
    private int mannerScore;
    private int yellowCards;
    private int redCards;

    private double avgGoal;
    private double avgAssist;
    private double avgAttackPoint;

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

    public double getWinRate() {
        return winRate;
    }

    public void setWinRate(double winRate) {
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

    public int getYellowCards() {
        return yellowCards;
    }

    public void setYellowCards(int yellowCards) {
        this.yellowCards = yellowCards;
    }

    public int getRedCards() {
        return redCards;
    }

    public void setRedCards(int redCards) {
        this.redCards = redCards;
    }

    public double getAvgGoal() {
        return avgGoal;
    }

    public void setAvgGoal(double avgGoal) {
        this.avgGoal = avgGoal;
    }

    public double getAvgAssist() {
        return avgAssist;
    }

    public void setAvgAssist(double avgAssist) {
        this.avgAssist = avgAssist;
    }

    public double getAvgAttackPoint() {
        return avgAttackPoint;
    }

    public void setAvgAttackPoint(double avgAttackPoint) {
        this.avgAttackPoint = avgAttackPoint;
    }

    public String getInitial() {
        if (nickname == null || nickname.trim().length() == 0) {
            return "K";
        }
        return nickname.substring(0, 1);
    }

    public String getDisplayClubName() {
        if (clubName == null || clubName.trim().length() == 0) {
            return "소속 클럽 없음";
        }
        return clubName;
    }

    public String getPositionText() {
        String main = (primaryPosition == null || primaryPosition.trim().length() == 0)
                ? "미설정"
                : primaryPosition;

        String sub = (subPositionText == null || subPositionText.trim().length() == 0)
                ? "미설정"
                : subPositionText;

        return main + " / " + sub;
    }
}