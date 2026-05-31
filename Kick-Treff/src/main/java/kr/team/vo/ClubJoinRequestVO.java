package kr.team.vo;

import java.util.Date;

/**
 * 클럽 가입 신청 VO.
 *
 * club_join_requests.status
 * 1 = PENDING   신청중
 * 2 = APPROVED  승인됨
 * 3 = REJECTED  거절됨
 * 4 = CANCELED  취소됨
 *
 * clubs.status
 * 1 = 모집중
 * 2 = 모집마감
 * 3 = 해체/비활성
 *
 * users.status
 * 1 = ACTIVE
 * 2 = SUSPENDED
 * 3 = DELETED
 */
public class ClubJoinRequestVO {

    private int requestId;
    private int userNum;
    private int clubNum;
    private int status;
    private Date requestedAt;
    private Date processedAt;
    private String rejectReason;
    private String requestMessage;

    /*
     * 신청자 기준 화면 출력용 클럽 정보
     */
    private String clubName;
    private String clubPhoto;
    private String clubRegion;
    private int clubStatus;
    private int clubTierScore;
    private String leaderNickname;
    private int memberCount;

    /*
     * 클럽장 기준 가입 신청 관리 화면 출력용 신청자 정보
     */
    private String userNickname;
    private String userProfileImage;
    private String primaryPosition;
    private int tierScore;
    private int userStatus;
    
    /*
     * 클럽장 가입 신청 관리 모달 출력용 신청자 누적 스탯
     */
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

    /*
     * 수락 전 재검증/화면 안내용 현재 소속팀 정보
     * 신청자가 이미 다른 팀에 가입한 경우 수락 불가 표시용.
     */
    private int currentClubNum;
    private String currentClubName;

    public int getRequestId() {
        return requestId;
    }

    public void setRequestId(int requestId) {
        this.requestId = requestId;
    }

    public int getUserNum() {
        return userNum;
    }

    public void setUserNum(int userNum) {
        this.userNum = userNum;
    }

    public int getClubNum() {
        return clubNum;
    }

    public void setClubNum(int clubNum) {
        this.clubNum = clubNum;
    }

    public int getStatus() {
        return status;
    }

    public void setStatus(int status) {
        this.status = status;
    }

    public Date getRequestedAt() {
        return requestedAt;
    }

    public void setRequestedAt(Date requestedAt) {
        this.requestedAt = requestedAt;
    }

    public Date getProcessedAt() {
        return processedAt;
    }

    public void setProcessedAt(Date processedAt) {
        this.processedAt = processedAt;
    }

    public String getRejectReason() {
        return rejectReason;
    }

    public void setRejectReason(String rejectReason) {
        this.rejectReason = rejectReason;
    }

    public String getRequestMessage() {
        return requestMessage;
    }

    public void setRequestMessage(String requestMessage) {
        this.requestMessage = requestMessage;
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

    public String getClubRegion() {
        return clubRegion;
    }

    public void setClubRegion(String clubRegion) {
        this.clubRegion = clubRegion;
    }

    public int getClubStatus() {
        return clubStatus;
    }

    public void setClubStatus(int clubStatus) {
        this.clubStatus = clubStatus;
    }

    public int getClubTierScore() {
        return clubTierScore;
    }

    public void setClubTierScore(int clubTierScore) {
        this.clubTierScore = clubTierScore;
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

    public String getUserNickname() {
        return userNickname;
    }

    public void setUserNickname(String userNickname) {
        this.userNickname = userNickname;
    }

    public String getUserProfileImage() {
        return userProfileImage;
    }

    public void setUserProfileImage(String userProfileImage) {
        this.userProfileImage = userProfileImage;
    }

    public String getPrimaryPosition() {
        return primaryPosition;
    }

    public void setPrimaryPosition(String primaryPosition) {
        this.primaryPosition = primaryPosition;
    }

    public int getTierScore() {
        return tierScore;
    }

    public void setTierScore(int tierScore) {
        this.tierScore = tierScore;
    }

    public int getUserStatus() {
        return userStatus;
    }

    public void setUserStatus(int userStatus) {
        this.userStatus = userStatus;
    }

    public int getCurrentClubNum() {
        return currentClubNum;
    }

    public void setCurrentClubNum(int currentClubNum) {
        this.currentClubNum = currentClubNum;
    }

    public String getCurrentClubName() {
        return currentClubName;
    }

    public void setCurrentClubName(String currentClubName) {
        this.currentClubName = currentClubName;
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

    /*
     * 가입 신청 상태 출력용
     */
    public String getStatusLabel() {
        switch (status) {
            case 1:
                return "신청중";
            case 2:
                return "승인됨";
            case 3:
                return "거절됨";
            case 4:
                return "취소됨";
            default:
                return "알 수 없음";
        }
    }

    public String getStatusCode() {
        switch (status) {
            case 1:
                return "PENDING";
            case 2:
                return "APPROVED";
            case 3:
                return "REJECTED";
            case 4:
                return "CANCELED";
            default:
                return "UNKNOWN";
        }
    }

    public String getStatusClass() {
        switch (status) {
            case 1:
                return "pending";
            case 2:
                return "approved";
            case 3:
                return "rejected";
            case 4:
                return "canceled";
            default:
                return "unknown";
        }
    }

    /*
     * 클럽 상태 출력용
     */
    public String getClubStatusLabel() {
        switch (clubStatus) {
            case 1:
                return "모집중";
            case 2:
                return "모집마감";
            case 3:
                return "해체됨";
            default:
                return "상태 미정";
        }
    }

    public String getClubStatusClass() {
        switch (clubStatus) {
            case 1:
                return "open";
            case 2:
                return "closed";
            case 3:
                return "disbanded";
            default:
                return "unknown";
        }
    }

    /*
     * 클럽 티어 출력용.
     * 신청자 기준 화면에서 기존에 사용하던 값.
     */
    public String getClubTierLabel() {
        return toTierLabel(clubTierScore);
    }

    public String getClubTierClass() {
        return getClubTierLabel().toLowerCase();
    }

    /*
     * 신청자 티어 출력용.
     * 클럽장 기준 가입 신청 관리 화면에서 사용.
     */
    public String getUserTierLabel() {
        return toTierLabel(tierScore);
    }

    public String getUserTierClass() {
        return getUserTierLabel().toLowerCase();
    }

    /*
     * 포지션 출력용.
     * DAO에서 GK/DF/MF/FW 문자열로 넣어도 되고,
     * 1/2/3/4 숫자 문자열로 넣어도 JSP에서는 동일하게 표시된다.
     */
    public String getPrimaryPositionLabel() {
        if (primaryPosition == null || primaryPosition.trim().length() == 0) {
            return "미설정";
        }

        String value = primaryPosition.trim().toUpperCase();

        if ("1".equals(value)) {
            return "GK";
        }
        if ("2".equals(value)) {
            return "DF";
        }
        if ("3".equals(value)) {
            return "MF";
        }
        if ("4".equals(value)) {
            return "FW";
        }

        if ("GK".equals(value) || "DF".equals(value) || "MF".equals(value) || "FW".equals(value)) {
            return value;
        }

        return primaryPosition;
    }

    public String getUserStatusLabel() {
        switch (userStatus) {
            case 1:
                return "정상";
            case 2:
                return "정지";
            case 3:
                return "탈퇴";
            default:
                return "상태 미정";
        }
    }

    public String getUserStatusClass() {
        switch (userStatus) {
            case 1:
                return "active";
            case 2:
                return "suspended";
            case 3:
                return "deleted";
            default:
                return "unknown";
        }
    }

    /*
     * 신청자 기준 화면에서 사용.
     * PENDING 상태만 신청 취소 가능.
     */
    public boolean isCancelable() {
        return status == 1;
    }

    /*
     * 클럽장 기준 화면에서 사용.
     */
    public boolean isPending() {
        return status == 1;
    }

    public boolean isProcessed() {
        return status == 2 || status == 3 || status == 4;
    }

    public boolean isAlreadyInClub() {
        return currentClubNum > 0;
    }

    /*
     * 승인 버튼 노출 여부.
     *
     * 조건:
     * 1. 가입 신청이 PENDING
     * 2. 신청자 계정이 ACTIVE
     * 3. 신청자가 아직 무소속
     */
    public boolean isApprovable() {
        return status == 1 && userStatus == 1 && currentClubNum <= 0;
    }

    /*
     * 거절은 PENDING 상태면 가능.
     * 이미 승인/거절/취소된 건은 다시 처리하지 않는다.
     */
    public boolean isRejectable() {
        return status == 1;
    }

    /*
     * 승인 버튼 대신 경고를 띄워야 하는 상황.
     */
    public boolean isApprovalBlocked() {
        return status == 1 && (userStatus != 1 || currentClubNum > 0);
    }

    public String getApprovalBlockReason() {
        if (status != 1) {
            return "";
        }

        if (userStatus == 2) {
            return "정지된 회원입니다.";
        }

        if (userStatus == 3) {
            return "탈퇴한 회원입니다.";
        }

        if (currentClubNum > 0) {
            if (currentClubName != null && currentClubName.trim().length() > 0) {
                return "이미 " + currentClubName + " 소속입니다.";
            }

            return "이미 다른 클럽에 소속되어 있습니다.";
        }

        return "";
    }

    private String toTierLabel(int score) {
        if (score >= 300) {
            return "DIAMOND";
        }
        if (score >= 100) {
            return "PLATINUM";
        }
        if (score >= 16) {
            return "GOLD";
        }
        if (score >= 6) {
            return "SILVER";
        }
        if (score >= 0) {
            return "BRONZE";
        }

        return "UNRANKED";
    }
}