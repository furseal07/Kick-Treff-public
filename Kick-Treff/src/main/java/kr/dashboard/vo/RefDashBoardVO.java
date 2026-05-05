package kr.dashboard.vo;

import java.util.Date;
import java.util.List;

/**
 * 심판 대시보드 데이터 묶음 VO
 *
 * 정책: 1구장 1심판 (매치당 심판 1명 배정)
 * 영역:
 *   1. WELCOME BANNER  (이름 + 총 진행 매치 수)
 *   2. 기록 입력 대기   (status=확정인데 결과 미입력)
 *   3. 다가오는 매치    (status=확정, 미래 일정)
 *   4. 최근 진행한 매치 (status=종료, 결과 있음)
 */
public class RefDashBoardVO {

    // ── WELCOME BANNER ──
    private String nickname;
    private int    totalRefereedCount;   // 총 진행한 매치 수

    // ── 기록 입력 대기 ──
    private List<MatchItemVO> pendingMatches;

    // ── 다가오는 매치 ──
    private List<MatchItemVO> upcomingMatches;

    // ── 최근 진행한 매치 ──
    private List<MatchItemVO> completedMatches;


    // ═══ 내부 VO ═══
    public static class MatchItemVO {
        private int     matchNum;
        private Date    matchDate;
        private String  weekday;          // 월/화/수...
        private String  timeLabel;        // "14:00~16:00"
        private String  homeClubName;
        private String  awayClubName;
        private String  venue;            // 구장명
        private String  scoreLabel;       // "3:1" (완료된 경우만)
        private String  status;           // PENDING/UPCOMING/COMPLETED
        
		public int getMatchNum() {
			return matchNum;
		}
		public void setMatchNum(int matchNum) {
			this.matchNum = matchNum;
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
		public void setTimeLabel(String timeLabel) {
			this.timeLabel = timeLabel;
		}
		public String getHomeClubName() {
			return homeClubName;
		}
		public void setHomeClubName(String homeClubName) {
			this.homeClubName = homeClubName;
		}
		public String getAwayClubName() {
			return awayClubName;
		}
		public void setAwayClubName(String awayClubName) {
			this.awayClubName = awayClubName;
		}
		public String getVenue() {
			return venue;
		}
		public void setVenue(String venue) {
			this.venue = venue;
		}
		public String getScoreLabel() {
			return scoreLabel;
		}
		public void setScoreLabel(String scoreLabel) {
			this.scoreLabel = scoreLabel;
		}
		public String getStatus() {
			return status;
		}
		public void setStatus(String status) {
			this.status = status;
		}
    }
    
    // ═══ getter/setter ═══
    
	public String getNickname() {
		return nickname;
	}


	public void setNickname(String nickname) {
		this.nickname = nickname;
	}


	public int getTotalRefereedCount() {
		return totalRefereedCount;
	}


	public void setTotalRefereedCount(int totalRefereedCount) {
		this.totalRefereedCount = totalRefereedCount;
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

}