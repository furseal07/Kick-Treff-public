package kr.team.vo;

import java.util.Date;

/**
 * 클럽 가입 신청 VO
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
     * 신청자 기준 가입 신청 내역 화면에서 필요한 클럽 정보
     */
    private String clubName;
    private String clubPhoto;
    private String clubRegion;
    private int clubStatus;
    private int clubTierScore;
    private String leaderNickname;
    private int memberCount;

    /*
     * 나중에 팀장 기준 가입 신청 관리 화면에서도 재사용할 신청자 정보
     */
    private String userNickname;
    private String userProfileImage;
    private String primaryPosition;
    private int tierScore;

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

    /*
     * JSP 출력용 상태 한글명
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

    /*
     * JSP 출력용 상태 코드
     */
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

    /*
     * JSP CSS 클래스용 상태명
     */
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
     * 클럽 모집 상태 한글명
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

    /*
     * 클럽 모집 상태 CSS 클래스
     */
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
     * 클럽 티어 점수 -> 티어명
     * 현재 프로젝트 기준:
     * 0~5 브론즈, 6~15 실버, 16~99 골드,
     * 100~299 플래티넘, 300 이상 다이아
     */
    public String getClubTierLabel() {
        if (clubTierScore >= 300) {
            return "DIAMOND";
        }
        if (clubTierScore >= 100) {
            return "PLATINUM";
        }
        if (clubTierScore >= 16) {
            return "GOLD";
        }
        if (clubTierScore >= 6) {
            return "SILVER";
        }
        return "BRONZE";
    }

    /*
     * 티어 CSS 클래스
     */
    public String getClubTierClass() {
        return getClubTierLabel().toLowerCase();
    }

    /*
     * 신청 취소 가능 여부
     * PENDING 상태만 취소 가능
     */
    public boolean isCancelable() {
        return status == 1;
    }
}