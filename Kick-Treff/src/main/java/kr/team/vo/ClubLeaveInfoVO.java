package kr.team.vo;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

/**
 * 클럽 탈퇴 화면 VO.
 *
 * clubs_member.status
 * 1 = ACTIVE
 * 2 = LEFT
 * 3 = KICKED
 *
 * clubs_member.role
 * 1 = MEMBER
 * 2 = LEADER
 */
public class ClubLeaveInfoVO {

    private int clubNum;
    private String clubName;
    private String clubPhoto;
    private String clubRegion;
    private int clubStatus;

    private int userNum;
    private String userNickname;

    private Date joinedAt;
    private int memberStatus;
    private int memberRole;

    private int leaderUserNum;
    private String leaderNickname;

    private int activeMemberCount;

    private List<ClubLeaveMatchVO> upcomingMatchList =
            new ArrayList<ClubLeaveMatchVO>();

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

    public int getUserNum() {
        return userNum;
    }

    public void setUserNum(int userNum) {
        this.userNum = userNum;
    }

    public String getUserNickname() {
        return userNickname;
    }

    public void setUserNickname(String userNickname) {
        this.userNickname = userNickname;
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

    public int getLeaderUserNum() {
        return leaderUserNum;
    }

    public void setLeaderUserNum(int leaderUserNum) {
        this.leaderUserNum = leaderUserNum;
    }

    public String getLeaderNickname() {
        return leaderNickname;
    }

    public void setLeaderNickname(String leaderNickname) {
        this.leaderNickname = leaderNickname;
    }

    public int getActiveMemberCount() {
        return activeMemberCount;
    }

    public void setActiveMemberCount(int activeMemberCount) {
        this.activeMemberCount = activeMemberCount;
    }

    public List<ClubLeaveMatchVO> getUpcomingMatchList() {
        return upcomingMatchList;
    }

    public void setUpcomingMatchList(List<ClubLeaveMatchVO> upcomingMatchList) {
        if (upcomingMatchList == null) {
            this.upcomingMatchList = new ArrayList<ClubLeaveMatchVO>();
        } else {
            this.upcomingMatchList = upcomingMatchList;
        }
    }

    public int getUpcomingMatchCount() {
        return upcomingMatchList == null ? 0 : upcomingMatchList.size();
    }

    public boolean isHasUpcomingMatches() {
        return getUpcomingMatchCount() > 0;
    }

    public boolean isActiveMember() {
        return memberStatus == 1;
    }

    public boolean isLeft() {
        return memberStatus == 2;
    }

    public boolean isKicked() {
        return memberStatus == 3;
    }

    public boolean isLeader() {
        return memberRole == 2;
    }

    public boolean isMember() {
        return memberRole == 1;
    }

    public boolean isLeaveAllowed() {
        return memberStatus == 1 && memberRole == 1;
    }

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

    public String getClubStatusLabel() {
        switch (clubStatus) {
            case 1:
                return "활성";
            case 2:
                return "모집마감";
            case 3:
                return "해체";
            default:
                return "상태 미정";
        }
    }

    public String getClubStatusClass() {
        switch (clubStatus) {
            case 1:
                return "active";
            case 2:
                return "closed";
            case 3:
                return "disbanded";
            default:
                return "unknown";
        }
    }

    public String getLeaveBlockReason() {
        if (memberStatus != 1) {
            return "현재 활동중인 클럽원이 아닙니다.";
        }

        if (memberRole == 2) {
            return "팀장은 바로 탈퇴할 수 없습니다. 팀장 권한 양도 또는 팀 해체를 먼저 진행해야 합니다.";
        }

        if (memberRole != 1) {
            return "일반 팀원만 클럽 탈퇴를 진행할 수 있습니다.";
        }

        return "";
    }
}