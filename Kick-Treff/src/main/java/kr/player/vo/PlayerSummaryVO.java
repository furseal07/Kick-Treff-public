package kr.player.vo;

/**
 * 선수 찾기 화면 상단 요약 VO
 */
public class PlayerSummaryVO {

    private int totalPlayerCount;
    private int clubPlayerCount;
    private int freePlayerCount;
    private int leaderCount;

    private int gkCount;
    private int dfCount;
    private int mfCount;
    private int fwCount;

    public int getTotalPlayerCount() {
        return totalPlayerCount;
    }

    public void setTotalPlayerCount(int totalPlayerCount) {
        this.totalPlayerCount = totalPlayerCount;
    }

    public int getClubPlayerCount() {
        return clubPlayerCount;
    }

    public void setClubPlayerCount(int clubPlayerCount) {
        this.clubPlayerCount = clubPlayerCount;
    }

    public int getFreePlayerCount() {
        return freePlayerCount;
    }

    public void setFreePlayerCount(int freePlayerCount) {
        this.freePlayerCount = freePlayerCount;
    }

    public int getLeaderCount() {
        return leaderCount;
    }

    public void setLeaderCount(int leaderCount) {
        this.leaderCount = leaderCount;
    }

    public int getGkCount() {
        return gkCount;
    }

    public void setGkCount(int gkCount) {
        this.gkCount = gkCount;
    }

    public int getDfCount() {
        return dfCount;
    }

    public void setDfCount(int dfCount) {
        this.dfCount = dfCount;
    }

    public int getMfCount() {
        return mfCount;
    }

    public void setMfCount(int mfCount) {
        this.mfCount = mfCount;
    }

    public int getFwCount() {
        return fwCount;
    }

    public void setFwCount(int fwCount) {
        this.fwCount = fwCount;
    }
}