package kr.users.stats.vo;

import java.util.Date;

/**
 * 마이페이지 개인 스탯 - 경기 이력 한 행 VO
 */
public class MyMatchHistoryVO {
    private int matchNum;
    private String matchTitle;
    private Date matchDate;
    private String resTime;
    private String stadiumName;
    private int sportType;
    private String sportLabel;

    private int homeClubNum;
    private String homeClubName;
    private Integer awayClubNum;
    private String awayClubName;
    private int myClubNum;
    private String opponentClubName;

    private int homeScore;
    private int awayScore;
    private String scoreLabel;
    private String resultCode;  // WIN / DRAW / LOSE
    private String resultLabel; // 승 / 무 / 패

    private int goal;
    private int assist;
    private int attackPoint;
    private int yellowCards;
    private int redCards;
    private boolean mom;

    public int getMatchNum() {
        return matchNum;
    }

    public void setMatchNum(int matchNum) {
        this.matchNum = matchNum;
    }

    public String getMatchTitle() {
        return matchTitle;
    }

    public void setMatchTitle(String matchTitle) {
        this.matchTitle = matchTitle;
    }

    public Date getMatchDate() {
        return matchDate;
    }

    public void setMatchDate(Date matchDate) {
        this.matchDate = matchDate;
    }

    public String getResTime() {
        return resTime;
    }

    public void setResTime(String resTime) {
        this.resTime = resTime;
    }

    public String getStadiumName() {
        return stadiumName;
    }

    public void setStadiumName(String stadiumName) {
        this.stadiumName = stadiumName;
    }

    public int getSportType() {
        return sportType;
    }

    public void setSportType(int sportType) {
        this.sportType = sportType;
    }

    public String getSportLabel() {
        return sportLabel;
    }

    public void setSportLabel(String sportLabel) {
        this.sportLabel = sportLabel;
    }

    public int getHomeClubNum() {
        return homeClubNum;
    }

    public void setHomeClubNum(int homeClubNum) {
        this.homeClubNum = homeClubNum;
    }

    public String getHomeClubName() {
        return homeClubName;
    }

    public void setHomeClubName(String homeClubName) {
        this.homeClubName = homeClubName;
    }

    public Integer getAwayClubNum() {
        return awayClubNum;
    }

    public void setAwayClubNum(Integer awayClubNum) {
        this.awayClubNum = awayClubNum;
    }

    public String getAwayClubName() {
        return awayClubName;
    }

    public void setAwayClubName(String awayClubName) {
        this.awayClubName = awayClubName;
    }

    public int getMyClubNum() {
        return myClubNum;
    }

    public void setMyClubNum(int myClubNum) {
        this.myClubNum = myClubNum;
    }

    public String getOpponentClubName() {
        return opponentClubName;
    }

    public void setOpponentClubName(String opponentClubName) {
        this.opponentClubName = opponentClubName;
    }

    public int getHomeScore() {
        return homeScore;
    }

    public void setHomeScore(int homeScore) {
        this.homeScore = homeScore;
    }

    public int getAwayScore() {
        return awayScore;
    }

    public void setAwayScore(int awayScore) {
        this.awayScore = awayScore;
    }

    public String getScoreLabel() {
        return scoreLabel;
    }

    public void setScoreLabel(String scoreLabel) {
        this.scoreLabel = scoreLabel;
    }

    public String getResultCode() {
        return resultCode;
    }

    public void setResultCode(String resultCode) {
        this.resultCode = resultCode;
    }

    public String getResultLabel() {
        return resultLabel;
    }

    public void setResultLabel(String resultLabel) {
        this.resultLabel = resultLabel;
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

    public int getAttackPoint() {
        return attackPoint;
    }

    public void setAttackPoint(int attackPoint) {
        this.attackPoint = attackPoint;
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

    public boolean isMom() {
        return mom;
    }

    public void setMom(boolean mom) {
        this.mom = mom;
    }
}