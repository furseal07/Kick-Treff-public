package kr.admin.vo;

import java.sql.Date;

/**
 * 관리자 회원 관리 VO
 *
 * USERS.role:
 * 1 = USR
 * 3 = REF
 * 9 = ADM
 *
 * 화면 표시용 LDR:
 * USERS.role = 1 이면서 clubs_member.role = 2 인 경우 LDR로 표시한다.
 *
 * USERS.status:
 * 1 = ACTIVE
 * 2 = SUSPENDED
 * 3 = DELETED
 */
public class AdminUserVO {

    private long userNum;
    private String loginId;
    private String name;
    private String nickname;
    private String email;
    private String phone;
    private int gender;
    private Date birthDate;
    private String zipcode;
    private String addressBasic;
    private String addressDetail;
    private String profileImage;

    private int role;
    private int status;
    private int tierScore;
    private int pointBalance;
    private Date suspendedUntil;
    private Date lastLoginAt;
    private Date createdAt;
    private Date updatedAt;

    private int clubNum;
    private String clubName;
    private String clubRegion;
    private int clubRole;

    private int matchCount;
    private int goalTotal;
    private int assistTotal;
    private int momCount;
    private int mannerCount;
    private int recordedMatchCount;

    private int reportReceivedCount;
    private int reportPendingCount;
    private int inquiryCount;
    private int postCount;
    private int commentCount;

    public long getUserNum() {
        return userNum;
    }

    public void setUserNum(long userNum) {
        this.userNum = userNum;
    }

    public String getLoginId() {
        return loginId;
    }

    public void setLoginId(String loginId) {
        this.loginId = loginId;
    }

    public String getName() {
        return name;
    }

    public String getMaskedName() {
        if (name == null || name.length() == 0) return "-";
        if (name.length() == 1) return name;
        return name.substring(0, 1) + "*";
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getNickname() {
        return nickname;
    }

    public String getDisplayNickname() {
        return nickname == null || nickname.length() == 0 ? "닉네임 없음" : nickname;
    }

    public void setNickname(String nickname) {
        this.nickname = nickname;
    }

    public String getEmail() {
        return email;
    }

    public String getDisplayEmail() {
        return email == null || email.length() == 0 ? "-" : email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPhone() {
        return phone;
    }

    public String getDisplayPhone() {
        return phone == null || phone.length() == 0 ? "-" : phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }

    public int getGender() {
        return gender;
    }

    public String getGenderLabel() {
        if (gender == 1) return "남자";
        if (gender == 2) return "여자";
        return "-";
    }

    public void setGender(int gender) {
        this.gender = gender;
    }

    public Date getBirthDate() {
        return birthDate;
    }

    public void setBirthDate(Date birthDate) {
        this.birthDate = birthDate;
    }

    public String getZipcode() {
        return zipcode;
    }

    public void setZipcode(String zipcode) {
        this.zipcode = zipcode;
    }

    public String getAddressBasic() {
        return addressBasic;
    }

    public void setAddressBasic(String addressBasic) {
        this.addressBasic = addressBasic;
    }

    public String getAddressDetail() {
        return addressDetail;
    }

    public void setAddressDetail(String addressDetail) {
        this.addressDetail = addressDetail;
    }

    public String getFullAddress() {
        String basic = addressBasic == null ? "" : addressBasic;
        String detail = addressDetail == null ? "" : addressDetail;

        String full = (basic + " " + detail).trim();
        return full.length() == 0 ? "-" : full;
    }

    public String getProfileImage() {
        return profileImage;
    }

    public String getDisplayProfileImage() {
        return profileImage == null || profileImage.length() == 0
                ? "/images/default-profile.png"
                : profileImage;
    }

    public void setProfileImage(String profileImage) {
        this.profileImage = profileImage;
    }

    public int getRole() {
        return role;
    }

    public String getRoleLabel() {
        if (role == 9) return "ADM";
        if (role == 3) return "REF";
        if (role == 1 && clubRole == 2) return "LDR";
        return "USR";
    }

    public String getRoleBadgeClass() {
        if (role == 9) return "role-adm";
        if (role == 3) return "role-ref";
        if (role == 1 && clubRole == 2) return "role-ldr";
        return "role-usr";
    }

    public void setRole(int role) {
        this.role = role;
    }

    public int getStatus() {
        return status;
    }

    public String getStatusLabel() {
        if (status == 1) return "ACTIVE";
        if (status == 2) return "SUSPENDED";
        if (status == 3) return "DELETED";
        return "UNKNOWN";
    }

    public String getStatusBadgeClass() {
        if (status == 1) return "status-active";
        if (status == 2) return "status-suspended";
        if (status == 3) return "status-deleted";
        return "status-unknown";
    }

    public void setStatus(int status) {
        this.status = status;
    }

    public int getTierScore() {
        return tierScore;
    }

    public String getTierLabel() {
        if (tierScore <= 0) return "미배치";
        if (tierScore <= 5) return "BRONZE";
        if (tierScore <= 15) return "SILVER";
        if (tierScore < 100) return "GOLD";
        if (tierScore < 300) return "PLATINUM";
        return "DIAMOND";
    }

    public String getTierBadgeClass() {
        if (tierScore <= 0) return "tier-unranked";
        if (tierScore <= 5) return "tier-bronze";
        if (tierScore <= 15) return "tier-silver";
        if (tierScore < 100) return "tier-gold";
        if (tierScore < 300) return "tier-platinum";
        return "tier-diamond";
    }

    public void setTierScore(int tierScore) {
        this.tierScore = tierScore;
    }

    public int getPointBalance() {
        return pointBalance;
    }

    public void setPointBalance(int pointBalance) {
        this.pointBalance = pointBalance;
    }

    public Date getSuspendedUntil() {
        return suspendedUntil;
    }

    public String getSuspensionLabel() {
        if (status != 2) return "-";
        if (suspendedUntil == null) return "무기한";
        return suspendedUntil.toString();
    }

    public void setSuspendedUntil(Date suspendedUntil) {
        this.suspendedUntil = suspendedUntil;
    }

    public Date getLastLoginAt() {
        return lastLoginAt;
    }

    public void setLastLoginAt(Date lastLoginAt) {
        this.lastLoginAt = lastLoginAt;
    }

    public Date getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Date createdAt) {
        this.createdAt = createdAt;
    }

    public Date getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(Date updatedAt) {
        this.updatedAt = updatedAt;
    }

    public int getClubNum() {
        return clubNum;
    }

    public boolean isHasClub() {
        return clubNum > 0;
    }

    public void setClubNum(int clubNum) {
        this.clubNum = clubNum;
    }

    public String getClubName() {
        return clubName;
    }

    public String getDisplayClubName() {
        return clubName == null || clubName.length() == 0 ? "무소속" : clubName;
    }

    public void setClubName(String clubName) {
        this.clubName = clubName;
    }

    public String getClubRegion() {
        return clubRegion;
    }

    public String getDisplayClubRegion() {
        return clubRegion == null || clubRegion.length() == 0 ? "-" : clubRegion;
    }

    public void setClubRegion(String clubRegion) {
        this.clubRegion = clubRegion;
    }

    public int getClubRole() {
        return clubRole;
    }

    public String getClubRoleLabel() {
        if (clubRole == 2) return "팀장";
        if (clubRole == 1) return "팀원";
        return "-";
    }

    public void setClubRole(int clubRole) {
        this.clubRole = clubRole;
    }

    public int getMatchCount() {
        return matchCount;
    }

    public void setMatchCount(int matchCount) {
        this.matchCount = matchCount;
    }

    public int getGoalTotal() {
        return goalTotal;
    }

    public void setGoalTotal(int goalTotal) {
        this.goalTotal = goalTotal;
    }

    public int getAssistTotal() {
        return assistTotal;
    }

    public void setAssistTotal(int assistTotal) {
        this.assistTotal = assistTotal;
    }

    public int getMomCount() {
        return momCount;
    }

    public void setMomCount(int momCount) {
        this.momCount = momCount;
    }

    public int getMannerCount() {
        return mannerCount;
    }

    public void setMannerCount(int mannerCount) {
        this.mannerCount = mannerCount;
    }

    public int getRecordedMatchCount() {
        return recordedMatchCount;
    }

    public void setRecordedMatchCount(int recordedMatchCount) {
        this.recordedMatchCount = recordedMatchCount;
    }

    public int getReportReceivedCount() {
        return reportReceivedCount;
    }

    public void setReportReceivedCount(int reportReceivedCount) {
        this.reportReceivedCount = reportReceivedCount;
    }

    public int getReportPendingCount() {
        return reportPendingCount;
    }

    public void setReportPendingCount(int reportPendingCount) {
        this.reportPendingCount = reportPendingCount;
    }

    public int getInquiryCount() {
        return inquiryCount;
    }

    public void setInquiryCount(int inquiryCount) {
        this.inquiryCount = inquiryCount;
    }

    public int getPostCount() {
        return postCount;
    }

    public void setPostCount(int postCount) {
        this.postCount = postCount;
    }

    public int getCommentCount() {
        return commentCount;
    }

    public void setCommentCount(int commentCount) {
        this.commentCount = commentCount;
    }
}