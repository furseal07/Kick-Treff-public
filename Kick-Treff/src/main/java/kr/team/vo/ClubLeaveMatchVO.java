package kr.team.vo;

import java.util.Date;

/**
 * 클럽 탈퇴 전 경고용 예정/진행 매치 VO.
 *
 * 탈퇴하려는 사용자가 이미 참석 확정한 예정/진행 매치를
 * 화면에서 경고하기 위해 사용한다.
 */
public class ClubLeaveMatchVO {

    private int matchNum;
    private String matchTitle;

    private int clubNum;
    private String clubName;

    private int opponentClubNum;
    private String opponentClubName;

    private int stadiumNum;
    private String stadiumName;
    private String stadiumAddress;

    private Date matchDate;
    private String matchTime;

    private int matchStatus;
    private int attendanceStatus;

    public int getMatchNum() {
        return matchNum;
    }

    public void setMatchNum(int matchNum) {
        this.matchNum = matchNum;
    }

    public String getMatchTitle() {
        return matchTitle;
    }

    public void setMatchTitle(String matchTitle) {
        this.matchTitle = matchTitle;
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

    public int getOpponentClubNum() {
        return opponentClubNum;
    }

    public void setOpponentClubNum(int opponentClubNum) {
        this.opponentClubNum = opponentClubNum;
    }

    public String getOpponentClubName() {
        return opponentClubName;
    }

    public void setOpponentClubName(String opponentClubName) {
        this.opponentClubName = opponentClubName;
    }

    public int getStadiumNum() {
        return stadiumNum;
    }

    public void setStadiumNum(int stadiumNum) {
        this.stadiumNum = stadiumNum;
    }

    public String getStadiumName() {
        return stadiumName;
    }

    public void setStadiumName(String stadiumName) {
        this.stadiumName = stadiumName;
    }

    public String getStadiumAddress() {
        return stadiumAddress;
    }

    public void setStadiumAddress(String stadiumAddress) {
        this.stadiumAddress = stadiumAddress;
    }

    public Date getMatchDate() {
        return matchDate;
    }

    public void setMatchDate(Date matchDate) {
        this.matchDate = matchDate;
    }

    public String getMatchTime() {
        return matchTime;
    }

    public void setMatchTime(String matchTime) {
        this.matchTime = matchTime;
    }

    public int getMatchStatus() {
        return matchStatus;
    }

    public void setMatchStatus(int matchStatus) {
        this.matchStatus = matchStatus;
    }

    public int getAttendanceStatus() {
        return attendanceStatus;
    }

    public void setAttendanceStatus(int attendanceStatus) {
        this.attendanceStatus = attendanceStatus;
    }

    public String getMatchStatusLabel() {
        switch (matchStatus) {
            case 1:
                return "모집중";
            case 2:
                return "확정";
            case 3:
                return "경기완료";
            case 4:
                return "취소";
            default:
                return "상태 미정";
        }
    }

    public String getMatchStatusClass() {
        switch (matchStatus) {
            case 1:
                return "recruiting";
            case 2:
                return "confirmed";
            case 3:
                return "completed";
            case 4:
                return "canceled";
            default:
                return "unknown";
        }
    }

    public String getAttendanceStatusLabel() {
        switch (attendanceStatus) {
            case 1:
                return "미응답";
            case 2:
                return "참석 확정";
            case 3:
                return "참석 취소";
            default:
                return "상태 미정";
        }
    }
}