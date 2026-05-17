package kr.users.vo;

/**
 * 회원 탈퇴 화면/검증용 요약 정보.
 *
 * USERS.role
 * 1 = USR
 * 3 = REF
 * 9 = ADM
 *
 * clubs_member.role
 * 1 = MEMBER
 * 2 = LEADER
 */
public class UserWithdrawalInfoVO {
    private int userNum;
    private int userRole;
    private int userStatus;

    private int clubNum;
    private String clubName;
    private int clubRole;

    private int activeMatchCount;

    public int getUserNum() {
        return userNum;
    }

    public void setUserNum(int userNum) {
        this.userNum = userNum;
    }

    public int getUserRole() {
        return userRole;
    }

    public void setUserRole(int userRole) {
        this.userRole = userRole;
    }

    public int getUserStatus() {
        return userStatus;
    }

    public void setUserStatus(int userStatus) {
        this.userStatus = userStatus;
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

    public int getClubRole() {
        return clubRole;
    }

    public void setClubRole(int clubRole) {
        this.clubRole = clubRole;
    }

    public int getActiveMatchCount() {
        return activeMatchCount;
    }

    public void setActiveMatchCount(int activeMatchCount) {
        this.activeMatchCount = activeMatchCount;
    }

    public boolean isActiveUser() {
        return userStatus == 1;
    }

    public boolean isRefAccount() {
        return userRole == 3;
    }

    public boolean isAdminAccount() {
        return userRole == 9;
    }

    public boolean isHasClub() {
        return clubNum > 0;
    }

    public boolean isClubLeader() {
        return clubRole == 2;
    }

    public boolean isClubMember() {
        return clubRole == 1;
    }

    public boolean isHasActiveMatches() {
        return activeMatchCount > 0;
    }

    public boolean isWithdrawBlocked() {
        return !isActiveUser() || isRefAccount() || isAdminAccount() || isClubLeader();
    }
}