package kr.admin.vo;

/**
 * 관리자 구장 관리 VO
 *
 * STADIUMS.status : 1=AVAILABLE, 2=SUSPENDED, 3=DELETED
 * STADIUMS.s_type : 1=축구, 2=풋살
 */
public class AdminStadiumVO {

    private long stadiumNum;
    private String name;
    private String address;
    private String photo;
    private int status;
    private String descri;
    private String phone;
    private int sportType;
    private int openTime;
    private int closeTime;
    private int fee;

    private long refUserNum;
    private String refNickname;
    private String refLoginId;
    private int refStatus;

    private int reservationCount;
    private int upcomingReservationCount;
    private int recruitingMatchCount;
    private int confirmedMatchCount;
    private int completedMatchCount;
    private int canceledMatchCount;
    private int activeFutureMatchCount;

    public long getStadiumNum() {
        return stadiumNum;
    }

    public void setStadiumNum(long stadiumNum) {
        this.stadiumNum = stadiumNum;
    }

    public String getName() {
        return name;
    }

    public String getDisplayName() {
        return name == null || name.length() == 0 ? "구장명 없음" : name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getAddress() {
        return address;
    }

    public String getDisplayAddress() {
        return address == null || address.length() == 0 ? "-" : address;
    }

    public void setAddress(String address) {
        this.address = address;
    }

    public String getPhoto() {
        return photo;
    }

    public String getDisplayPhoto() {
        return photo == null || photo.length() == 0 ? "/images/default-stadium.jpg" : photo;
    }

    public void setPhoto(String photo) {
        this.photo = photo;
    }

    public int getStatus() {
        return status;
    }

    public String getStatusLabel() {
        if (status == 1) return "AVAILABLE";
        if (status == 2) return "SUSPENDED";
        if (status == 3) return "DELETED";
        return "UNKNOWN";
    }

    public String getStatusKoLabel() {
        if (status == 1) return "운영";
        if (status == 2) return "점검";
        if (status == 3) return "폐쇄";
        return "미정";
    }

    public String getStatusBadgeClass() {
        if (status == 1) return "status-available";
        if (status == 2) return "status-suspended";
        if (status == 3) return "status-deleted";
        return "status-unknown";
    }

    public void setStatus(int status) {
        this.status = status;
    }

    public String getDescri() {
        return descri;
    }

    public String getDisplayDescri() {
        return descri == null || descri.length() == 0 ? "등록된 구장 소개가 없습니다." : descri;
    }

    public void setDescri(String descri) {
        this.descri = descri;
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

    public int getSportType() {
        return sportType;
    }

    public String getSportTypeLabel() {
        if (sportType == 1) return "축구";
        if (sportType == 2) return "풋살";
        return "기타";
    }

    public String getSportTypeBadgeClass() {
        if (sportType == 1) return "sport-football";
        if (sportType == 2) return "sport-futsal";
        return "sport-etc";
    }

    public void setSportType(int sportType) {
        this.sportType = sportType;
    }

    public int getOpenTime() {
        return openTime;
    }

    public void setOpenTime(int openTime) {
        this.openTime = openTime;
    }

    public int getCloseTime() {
        return closeTime;
    }

    public void setCloseTime(int closeTime) {
        this.closeTime = closeTime;
    }

    public String getOperatingTimeLabel() {
        if (openTime <= 0 && closeTime <= 0) return "-";
        return String.format("%02d:00 - %02d:00", openTime, closeTime);
    }

    public int getFee() {
        return fee;
    }

    public void setFee(int fee) {
        this.fee = fee;
    }

    public long getRefUserNum() {
        return refUserNum;
    }

    public void setRefUserNum(long refUserNum) {
        this.refUserNum = refUserNum;
    }

    public String getRefNickname() {
        return refNickname;
    }

    public String getDisplayRefNickname() {
        return refNickname == null || refNickname.length() == 0 ? "미배정" : refNickname;
    }

    public void setRefNickname(String refNickname) {
        this.refNickname = refNickname;
    }

    public String getRefLoginId() {
        return refLoginId;
    }

    public String getDisplayRefLoginId() {
        return refLoginId == null || refLoginId.length() == 0 ? "-" : refLoginId;
    }

    public void setRefLoginId(String refLoginId) {
        this.refLoginId = refLoginId;
    }

    public int getRefStatus() {
        return refStatus;
    }

    public String getRefStatusLabel() {
        if (refStatus == 1) return "ACTIVE";
        if (refStatus == 2) return "SUSPENDED";
        if (refStatus == 3) return "DELETED";
        return "-";
    }

    public void setRefStatus(int refStatus) {
        this.refStatus = refStatus;
    }

    public int getReservationCount() {
        return reservationCount;
    }

    public void setReservationCount(int reservationCount) {
        this.reservationCount = reservationCount;
    }

    public int getUpcomingReservationCount() {
        return upcomingReservationCount;
    }

    public void setUpcomingReservationCount(int upcomingReservationCount) {
        this.upcomingReservationCount = upcomingReservationCount;
    }

    public int getRecruitingMatchCount() {
        return recruitingMatchCount;
    }

    public void setRecruitingMatchCount(int recruitingMatchCount) {
        this.recruitingMatchCount = recruitingMatchCount;
    }

    public int getConfirmedMatchCount() {
        return confirmedMatchCount;
    }

    public void setConfirmedMatchCount(int confirmedMatchCount) {
        this.confirmedMatchCount = confirmedMatchCount;
    }

    public int getCompletedMatchCount() {
        return completedMatchCount;
    }

    public void setCompletedMatchCount(int completedMatchCount) {
        this.completedMatchCount = completedMatchCount;
    }

    public int getCanceledMatchCount() {
        return canceledMatchCount;
    }

    public void setCanceledMatchCount(int canceledMatchCount) {
        this.canceledMatchCount = canceledMatchCount;
    }

    public int getActiveFutureMatchCount() {
        return activeFutureMatchCount;
    }

    public void setActiveFutureMatchCount(int activeFutureMatchCount) {
        this.activeFutureMatchCount = activeFutureMatchCount;
    }
}