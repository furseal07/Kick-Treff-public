package kr.dashboard.vo;

import java.util.Date;
import java.util.List;

/**
 * 심판 메인 대시보드 VO
 *
 * REF-MAIN 구성:
 * - 심판 기본 정보
 * - 소속 구장 목록
 * - 오늘 기록 대상 경기
 * - 48시간 내 기록 대기 경기
 * - 이번 주 예정 경기 요약
 * - 최근 기록 이력
 */
public class RefDashBoardVO {

    private long refUserNum;
    private String loginId;
    private String name;
    private String nickname;
    private String profileImage;

    private int stadiumCount;
    private int todayRecordCount;
    private int pendingRecordCount;
    private int weekConfirmedCount;
    private int upcomingCount;
    private int overdueRecordCount;
    private int totalRefereedCount;
    private int monthRefereedCount;

    private List<StadiumItemVO> stadiums;
    private List<MatchItemVO> todayMatches;
    private List<MatchItemVO> pendingMatches;
    private List<MatchItemVO> upcomingMatches;
    private List<MatchItemVO> completedMatches;

    public long getRefUserNum() {
        return refUserNum;
    }

    public void setRefUserNum(long refUserNum) {
        this.refUserNum = refUserNum;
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

    public String getName() {
        return name;
    }

    public String getDisplayName() {
        if (nickname != null && nickname.length() > 0) return nickname;
        if (name != null && name.length() > 0) return name;
        return "심판";
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getNickname() {
        return nickname;
    }

    public String getDisplayNickname() {
        return nickname == null || nickname.length() == 0 ? "심판" : nickname;
    }

    public void setNickname(String nickname) {
        this.nickname = nickname;
    }

    public String getProfileImage() {
        return profileImage;
    }

    public String getDisplayProfileImage() {
        return profileImage == null || profileImage.length() == 0 ? "" : profileImage;
    }

    public void setProfileImage(String profileImage) {
        this.profileImage = profileImage;
    }

    public int getStadiumCount() {
        return stadiumCount;
    }

    public void setStadiumCount(int stadiumCount) {
        this.stadiumCount = stadiumCount;
    }

    public int getTodayRecordCount() {
        return todayRecordCount;
    }

    public void setTodayRecordCount(int todayRecordCount) {
        this.todayRecordCount = todayRecordCount;
    }

    public int getPendingRecordCount() {
        return pendingRecordCount;
    }

    public void setPendingRecordCount(int pendingRecordCount) {
        this.pendingRecordCount = pendingRecordCount;
    }

    public int getWeekConfirmedCount() {
        return weekConfirmedCount;
    }

    public void setWeekConfirmedCount(int weekConfirmedCount) {
        this.weekConfirmedCount = weekConfirmedCount;
    }

    public int getUpcomingCount() {
        return upcomingCount;
    }

    public void setUpcomingCount(int upcomingCount) {
        this.upcomingCount = upcomingCount;
    }

    public int getOverdueRecordCount() {
        return overdueRecordCount;
    }

    public void setOverdueRecordCount(int overdueRecordCount) {
        this.overdueRecordCount = overdueRecordCount;
    }

    public int getTotalRefereedCount() {
        return totalRefereedCount;
    }

    public void setTotalRefereedCount(int totalRefereedCount) {
        this.totalRefereedCount = totalRefereedCount;
    }

    public int getMonthRefereedCount() {
        return monthRefereedCount;
    }

    public void setMonthRefereedCount(int monthRefereedCount) {
        this.monthRefereedCount = monthRefereedCount;
    }

    public List<StadiumItemVO> getStadiums() {
        return stadiums;
    }

    public void setStadiums(List<StadiumItemVO> stadiums) {
        this.stadiums = stadiums;
    }

    public List<MatchItemVO> getTodayMatches() {
        return todayMatches;
    }

    public void setTodayMatches(List<MatchItemVO> todayMatches) {
        this.todayMatches = todayMatches;
    }

    public List<MatchItemVO> getPendingMatches() {
        return pendingMatches;
    }

    public void setPendingMatches(List<MatchItemVO> pendingMatches) {
        this.pendingMatches = pendingMatches;
    }

    public List<MatchItemVO> getUpcomingMatches() {
        return upcomingMatches;
    }

    public void setUpcomingMatches(List<MatchItemVO> upcomingMatches) {
        this.upcomingMatches = upcomingMatches;
    }

    public List<MatchItemVO> getCompletedMatches() {
        return completedMatches;
    }

    public void setCompletedMatches(List<MatchItemVO> completedMatches) {
        this.completedMatches = completedMatches;
    }

    public static class StadiumItemVO {
        private long stadiumNum;
        private String name;
        private String address;
        private String phone;
        private int status;
        private int sportType;
        private int openTime;
        private int closeTime;
        private int fee;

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
            if (status == 1) return "AVAILABLE";
            if (status == 2) return "SUSPENDED";
            if (status == 3) return "DELETED";
            return "UNKNOWN";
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
    }

    public static class MatchItemVO {
        private long matchNum;
        private String matchTitle;
        private Date matchDate;
        private String weekday;
        private String timeLabel;
        private String homeClubName;
        private String awayClubName;
        private String venue;
        private long stadiumNum;
        private int sportType;
        private int pnum;
        private int tier;
        private int matchStatus;
        private String scoreLabel;
        private String viewStatus;
        private double elapsedHours;

        public long getMatchNum() {
            return matchNum;
        }

        public void setMatchNum(long matchNum) {
            this.matchNum = matchNum;
        }

        public String getMatchTitle() {
            return matchTitle;
        }

        public String getDisplayMatchTitle() {
            return matchTitle == null || matchTitle.length() == 0 ? "매치 제목 없음" : matchTitle;
        }

        public void setMatchTitle(String matchTitle) {
            this.matchTitle = matchTitle;
        }

        public Date getMatchDate() {
            return matchDate;
        }

        public void setMatchDate(Date matchDate) {
            this.matchDate = matchDate;
        }

        public String getWeekday() {
            return weekday;
        }

        public void setWeekday(String weekday) {
            this.weekday = weekday;
        }

        public String getTimeLabel() {
            return timeLabel;
        }

        public String getDisplayTimeLabel() {
            return timeLabel == null || timeLabel.length() == 0 ? "-" : timeLabel;
        }

        public void setTimeLabel(String timeLabel) {
            this.timeLabel = timeLabel;
        }

        public String getHomeClubName() {
            return homeClubName;
        }

        public String getDisplayHomeClubName() {
            return homeClubName == null || homeClubName.length() == 0 ? "홈팀" : homeClubName;
        }

        public void setHomeClubName(String homeClubName) {
            this.homeClubName = homeClubName;
        }

        public String getAwayClubName() {
            return awayClubName;
        }

        public String getDisplayAwayClubName() {
            return awayClubName == null || awayClubName.length() == 0 ? "상대팀 미정" : awayClubName;
        }

        public void setAwayClubName(String awayClubName) {
            this.awayClubName = awayClubName;
        }

        public String getVenue() {
            return venue;
        }

        public String getDisplayVenue() {
            return venue == null || venue.length() == 0 ? "-" : venue;
        }

        public void setVenue(String venue) {
            this.venue = venue;
        }

        public long getStadiumNum() {
            return stadiumNum;
        }

        public void setStadiumNum(long stadiumNum) {
            this.stadiumNum = stadiumNum;
        }

        public int getSportType() {
            return sportType;
        }

        public String getSportTypeLabel() {
            if (sportType == 1) return "축구";
            if (sportType == 2) return "풋살";
            return "기타";
        }

        public void setSportType(int sportType) {
            this.sportType = sportType;
        }

        public int getPnum() {
            return pnum;
        }

        public void setPnum(int pnum) {
            this.pnum = pnum;
        }

        public int getTier() {
            return tier;
        }

        public String getTierLabel() {
            if (tier == 1) return "BRONZE";
            if (tier == 2) return "SILVER";
            if (tier == 3) return "GOLD";
            if (tier == 4) return "PLATINUM";
            if (tier == 5) return "DIAMOND";
            return "FREE";
        }

        public void setTier(int tier) {
            this.tier = tier;
        }

        public int getMatchStatus() {
            return matchStatus;
        }

        public void setMatchStatus(int matchStatus) {
            this.matchStatus = matchStatus;
        }

        public String getScoreLabel() {
            return scoreLabel;
        }

        public String getDisplayScoreLabel() {
            return scoreLabel == null || scoreLabel.length() == 0 ? "- : -" : scoreLabel;
        }

        public void setScoreLabel(String scoreLabel) {
            this.scoreLabel = scoreLabel;
        }

        public String getViewStatus() {
            return viewStatus;
        }

        public void setViewStatus(String viewStatus) {
            this.viewStatus = viewStatus;
        }

        public double getElapsedHours() {
            return elapsedHours;
        }

        public void setElapsedHours(double elapsedHours) {
            this.elapsedHours = elapsedHours;
        }

        public String getElapsedLabel() {
            if (elapsedHours <= 0) return "-";
            if (elapsedHours < 1) return "1시간 미만 경과";
            if (elapsedHours < 24) return ((int) elapsedHours) + "시간 경과";

            int days = (int) (elapsedHours / 24);
            int hours = (int) (elapsedHours % 24);

            if (hours == 0) {
                return days + "일 경과";
            }

            return days + "일 " + hours + "시간 경과";
        }
    }
}