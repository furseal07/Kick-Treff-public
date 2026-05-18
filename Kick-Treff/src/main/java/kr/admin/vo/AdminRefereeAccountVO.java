package kr.admin.vo;

import java.sql.Date;

/**
 * 관리자 심판 계정 관리 VO
 *
 * USERS.role   : 3 = REF
 * USERS.status : 1=ACTIVE, 2=SUSPENDED, 3=DELETED
 */
public class AdminRefereeAccountVO {

    private long userNum;
    private String loginId;
    private String passwd;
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
    private int status;
    private Date suspendedUntil;
    private Date lastLoginAt;
    private Date createdAt;
    private Date updatedAt;

    private int assignedStadiumCount;
    private String assignedStadiumNames;
    private int activeFutureMatchCount;
    private int completedRecordCount;
    private int pendingRecordCount;

    public long getUserNum() {
        return userNum;
    }

    public void setUserNum(long userNum) {
        this.userNum = userNum;
    }

    public String getLoginId() {
        return loginId;
    }

    public String getDisplayLoginId() {
        return loginId == null || loginId.length() == 0 ? "-" : loginId;
    }

    public void setLoginId(String loginId) {
        this.loginId = loginId;
    }

    public String getPasswd() {
        return passwd;
    }

    public void setPasswd(String passwd) {
        this.passwd = passwd;
    }

    public String getName() {
        return name;
    }

    public String getDisplayName() {
        return name == null || name.length() == 0 ? "-" : name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getNickname() {
        return nickname;
    }

    public String getDisplayNickname() {
        return nickname == null || nickname.length() == 0 ? "심판명 없음" : nickname;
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

    public String getDisplayZipcode() {
        return zipcode == null || zipcode.length() == 0 ? "00000" : zipcode;
    }

    public void setZipcode(String zipcode) {
        this.zipcode = zipcode;
    }

    public String getAddressBasic() {
        return addressBasic;
    }

    public String getDisplayAddressBasic() {
        return addressBasic == null || addressBasic.length() == 0 ? "관리자 생성 심판 계정" : addressBasic;
    }

    public void setAddressBasic(String addressBasic) {
        this.addressBasic = addressBasic;
    }

    public String getAddressDetail() {
        return addressDetail;
    }

    public String getCareerMemo() {
        return addressDetail == null || addressDetail.length() == 0 ? "-" : addressDetail;
    }

    public void setAddressDetail(String addressDetail) {
        this.addressDetail = addressDetail;
    }

    public String getProfileImage() {
        return profileImage;
    }

    public String getDisplayProfileImage() {
        return profileImage == null || profileImage.length() == 0 ? "/uploads/profile/default-ref.png" : profileImage;
    }

    public void setProfileImage(String profileImage) {
        this.profileImage = profileImage;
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

    public Date getSuspendedUntil() {
        return suspendedUntil;
    }

    public String getSuspendedUntilLabel() {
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

    public int getAssignedStadiumCount() {
        return assignedStadiumCount;
    }

    public void setAssignedStadiumCount(int assignedStadiumCount) {
        this.assignedStadiumCount = assignedStadiumCount;
    }

    public String getAssignedStadiumNames() {
        return assignedStadiumNames;
    }

    public String getDisplayAssignedStadiumNames() {
        return assignedStadiumNames == null || assignedStadiumNames.length() == 0 ? "미배정" : assignedStadiumNames;
    }

    public void setAssignedStadiumNames(String assignedStadiumNames) {
        this.assignedStadiumNames = assignedStadiumNames;
    }

    public int getActiveFutureMatchCount() {
        return activeFutureMatchCount;
    }

    public void setActiveFutureMatchCount(int activeFutureMatchCount) {
        this.activeFutureMatchCount = activeFutureMatchCount;
    }

    public int getCompletedRecordCount() {
        return completedRecordCount;
    }

    public void setCompletedRecordCount(int completedRecordCount) {
        this.completedRecordCount = completedRecordCount;
    }

    public int getPendingRecordCount() {
        return pendingRecordCount;
    }

    public void setPendingRecordCount(int pendingRecordCount) {
        this.pendingRecordCount = pendingRecordCount;
    }
}