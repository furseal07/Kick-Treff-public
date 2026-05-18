package kr.admin.vo;

/**
 * 관리자 구장 등록/수정 화면에서 사용하는 심판 선택 VO
 */
public class AdminRefereeVO {

    private long userNum;
    private String loginId;
    private String name;
    private String nickname;
    private String email;
    private String phone;
    private int status;
    private int assignedStadiumCount;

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

    public int getStatus() {
        return status;
    }

    public String getStatusLabel() {
        if (status == 1) return "ACTIVE";
        if (status == 2) return "SUSPENDED";
        if (status == 3) return "DELETED";
        return "UNKNOWN";
    }

    public void setStatus(int status) {
        this.status = status;
    }

    public int getAssignedStadiumCount() {
        return assignedStadiumCount;
    }

    public void setAssignedStadiumCount(int assignedStadiumCount) {
        this.assignedStadiumCount = assignedStadiumCount;
    }

    public String getOptionLabel() {
        return getDisplayNickname()
                + " / @" + loginId
                + " / 배정 " + assignedStadiumCount + "개";
    }
}