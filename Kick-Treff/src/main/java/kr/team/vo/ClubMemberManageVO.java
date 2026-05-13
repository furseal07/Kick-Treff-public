package kr.team.vo;

import java.util.Date;

/**
 * 클럽 선수 관리 화면 VO.
 *
 * clubs_member.status
 * 1 = ACTIVE   정상 소속
 * 2 = LEFT     자진 탈퇴
 * 3 = KICKED   강퇴
 *
 * clubs_member.role
 * 1 = MEMBER   일반 팀원
 * 2 = LEADER   팀장
 *
 * users.status
 * 1 = ACTIVE
 * 2 = SUSPENDED
 * 3 = DELETED
 */
public class ClubMemberManageVO {

    private int clubNum;
    private int userNum;

    private Date joinedAt;
    private int memberStatus;
    private int memberRole;

    private String loginId;
    private String userName;
    private String nickname;
    private String profileImage;
    private int userStatus;
    private int tierScore;
    private String primaryPosition;

    /*
     * 추후 경기 기록 연동용.
     * 현재 DB에 match_player_records가 있으므로
     * DAO에서 집계해서 넣을 수 있게 미리 필드 준비.
     */
    private int matchCount;
    private int goalCount;
    private int assistCount;
    private int momCount;

    /*
     * 현재 로그인한 클럽장 기준 화면 제어용.
     */
    private boolean me;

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

    public Date getJoinedAt() {
        return joinedAt;
    }

    public void setJoinedAt(Date joinedAt) {
        this.joinedAt = joinedAt;
    }

    public int getMemberStatus() {
        return memberStatus;
    }

    public void setMemberStatus(int memberStatus) {
        this.memberStatus = memberStatus;
    }

    public int getMemberRole() {
        return memberRole;
    }

    public void setMemberRole(int memberRole) {
        this.memberRole = memberRole;
    }

    public String getLoginId() {
        return loginId;
    }

    public void setLoginId(String loginId) {
        this.loginId = loginId;
    }

    public String getUserName() {
        return userName;
    }

    public void setUserName(String userName) {
        this.userName = userName;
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

    public int getUserStatus() {
        return userStatus;
    }

    public void setUserStatus(int userStatus) {
        this.userStatus = userStatus;
    }

    public int getTierScore() {
        return tierScore;
    }

    public void setTierScore(int tierScore) {
        this.tierScore = tierScore;
    }

    public String getPrimaryPosition() {
        return primaryPosition;
    }

    public void setPrimaryPosition(String primaryPosition) {
        this.primaryPosition = primaryPosition;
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

    public boolean isMe() {
        return me;
    }

    public void setMe(boolean me) {
        this.me = me;
    }

    /*
     * JSP 출력용: 멤버 역할
     */
    public String getMemberRoleLabel() {
        switch (memberRole) {
            case 2:
                return "팀장";
            case 1:
                return "팀원";
            default:
                return "역할 미정";
        }
    }

    public String getMemberRoleClass() {
        switch (memberRole) {
            case 2:
                return "leader";
            case 1:
                return "member";
            default:
                return "unknown";
        }
    }

    /*
     * JSP 출력용: 소속 상태
     */
    public String getMemberStatusLabel() {
        switch (memberStatus) {
            case 1:
                return "활동중";
            case 2:
                return "탈퇴";
            case 3:
                return "강퇴";
            default:
                return "상태 미정";
        }
    }

    public String getMemberStatusClass() {
        switch (memberStatus) {
            case 1:
                return "active";
            case 2:
                return "left";
            case 3:
                return "kicked";
            default:
                return "unknown";
        }
    }

    /*
     * JSP 출력용: 회원 계정 상태
     */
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
     * JSP 출력용: 주 포지션
     *
     * DB User_Position.position 값
     * 1 = GK
     * 2 = DF
     * 3 = MF
     * 4 = FW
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

    public String getPrimaryPositionClass() {
        String label = getPrimaryPositionLabel();

        if ("GK".equals(label)) {
            return "gk";
        }

        if ("DF".equals(label)) {
            return "df";
        }

        if ("MF".equals(label)) {
            return "mf";
        }

        if ("FW".equals(label)) {
            return "fw";
        }

        return "unknown";
    }

    /*
     * JSP 출력용: 티어
     */
    public String getUserTierLabel() {
        if (tierScore >= 300) {
            return "DIAMOND";
        }

        if (tierScore >= 100) {
            return "PLATINUM";
        }

        if (tierScore >= 16) {
            return "GOLD";
        }

        if (tierScore >= 6) {
            return "SILVER";
        }

        if (tierScore >= 0) {
            return "BRONZE";
        }

        return "UNRANKED";
    }

    public String getUserTierClass() {
        return getUserTierLabel().toLowerCase();
    }

    /*
     * 클럽장 화면에서 강퇴 버튼 노출 여부.
     *
     * 조건:
     * 1. 현재 정상 소속
     * 2. 일반 팀원
     * 3. 자기 자신이 아님
     */
    public boolean isKickable() {
        return memberStatus == 1 && memberRole == 1 && !me;
    }

    /*
     * 팀장 본인은 강퇴/관리 버튼을 막는다.
     */
    public boolean isLeader() {
        return memberRole == 2;
    }

    public boolean isActiveMember() {
        return memberStatus == 1;
    }

    public boolean isKicked() {
        return memberStatus == 3;
    }

    public boolean isLeft() {
        return memberStatus == 2;
    }
}