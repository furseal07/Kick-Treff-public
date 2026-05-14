package kr.player.vo;

/**
 * 선수 상세 화면용 VO
 *
 * PlayerListVO를 상속해서 목록 카드에서 쓰던 기본 정보를 그대로 재사용한다.
 * 추가로 상세 화면에서 필요한 소개 문구, 평균 스탯, 채팅 가능 여부 등을 담는다.
 */
public class PlayerDetailVO extends PlayerListVO {

    // 상세 화면 상단 문구
    private String profileHeadline;
    private String activityNote;

    // 평균 스탯
    private double avgGoal;
    private double avgAssist;
    private double avgAttackPoint;

    // 득점 포인트 = 골 + 어시스트
    private int attackPoint;

    // 로그인 사용자 기준 채팅 가능 여부
    private boolean canChat;

    // 로그인 사용자 기준 본인 여부
    private boolean mine;

    public String getProfileHeadline() {
        return profileHeadline;
    }

    public void setProfileHeadline(String profileHeadline) {
        this.profileHeadline = profileHeadline;
    }

    public String getActivityNote() {
        return activityNote;
    }

    public void setActivityNote(String activityNote) {
        this.activityNote = activityNote;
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

    public int getAttackPoint() {
        return attackPoint;
    }

    public void setAttackPoint(int attackPoint) {
        this.attackPoint = attackPoint;
    }

    public boolean isCanChat() {
        return canChat;
    }

    public void setCanChat(boolean canChat) {
        this.canChat = canChat;
    }

    public boolean isMine() {
        return mine;
    }

    public void setMine(boolean mine) {
        this.mine = mine;
    }

    /**
     * 상세 화면에서 사용할 대표 소개 문구
     */
    public String getDisplayHeadline() {
        if (profileHeadline != null && profileHeadline.trim().length() > 0) {
            return profileHeadline;
        }

        return getDisplayTierLabel() + " · " + getPositionText() + " 플레이어";
    }

    /**
     * 최근 로그인 표시값
     */
    public String getDisplayLastLoginLabel() {
        if (getLastLoginLabel() == null || getLastLoginLabel().trim().length() == 0) {
            return "최근 접속 정보 없음";
        }

        return getLastLoginLabel();
    }

    /**
     * 활동 메모 표시값
     */
    public String getDisplayActivityNote() {
        if (activityNote == null || activityNote.trim().length() == 0) {
            return "아직 충분한 경기 데이터가 없습니다.";
        }

        return activityNote;
    }
}