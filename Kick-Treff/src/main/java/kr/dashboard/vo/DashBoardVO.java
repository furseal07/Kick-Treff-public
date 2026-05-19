package kr.dashboard.vo;

import java.util.Date;
import java.util.List;

/**
 * 사용자 대시보드 데이터 묶음 (1인 1팀 정책)
 */
public class DashBoardVO {

    // ── welcome banner ──
    private String   nickname;
    private String   profileImage; 
    private String   tierLabel;       // BRONZE/SILVER/GOLD/PLATINUM/DIAMOND/UNRANKED
    private String   primaryPosition; // GK/DF/MF/FW
    private MyClubVO myClub;          // null 가능 (미소속)
 
    // ── 나의 기록 ──
    private int playedCount;
    private int winCount;
    private int drawCount;
    private int loseCount;
    private int winRate;
    private int goalCount;
    private int assistCount;
    private int momCount;
 
    // ── 경기 일정/결과 ──
    private List<MatchItemVO> matches;
 
    // ── 내가 쓴 게시글 ──
    private List<MyPostVO> myPosts;
 
    // ── 채팅/알림 (4건) ──
    private List<ChatItemVO> chats;
 
    // ── 하단 ──
    private int    mannerScore;
    private int    pointBalance;
    private String tierProgressNote;
    private List<AlarmVO> recentAlarms;
 
 
    // ═══ 내부 VO ═══
    public static class MyClubVO {
        private int    clubNum;
        private String clubName;
        private String region;
        private String roleLabel;     // CAPTAIN / MEMBER
        private String clubPhoto;
        
        
		public String getClubPhoto() {
			return clubPhoto;
		}
		public void setClubPhoto(String clubPhoto) {
			this.clubPhoto = clubPhoto;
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
		public String getRegion() {
			return region;
		}
		public void setRegion(String region) {
			this.region = region;
		}
		public String getRoleLabel() {
			return roleLabel;
		}
		public void setRoleLabel(String roleLabel) {
			this.roleLabel = roleLabel;
		}
    }
 
    public static class MatchItemVO {
        private int     matchNum;
        private Date    matchDate;
        private String  weekday;
        private String  timeLabel;
        private String  teamsLine;
        private String  venue;
        private String  status;       // UPCOMING/WIN/DRAW/LOSS/DONE
        private String  scoreLabel;
        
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
		public String getTeamsLine() {
			return teamsLine;
		}
		public void setTeamsLine(String teamsLine) {
			this.teamsLine = teamsLine;
		}
		public String getVenue() {
			return venue;
		}
		public void setVenue(String venue) {
			this.venue = venue;
		}
		public String getStatus() {
			return status;
		}
		public void setStatus(String status) {
			this.status = status;
		}
		public String getScoreLabel() {
			return scoreLabel;
		}
		public void setScoreLabel(String scoreLabel) {
			this.scoreLabel = scoreLabel;
		}
    }
 
    public static class MyPostVO {
        private int     boardNum;
        private String  category;       // FREE/NOTICE/TEAM
        private String  categoryLabel;
        private String  title;
        private Date    createdAt;
        
		public int getBoardNum() {
			return boardNum;
		}
		public void setBoardNum(int boardNum) {
			this.boardNum = boardNum;
		}
		public String getCategory() {
			return category;
		}
		public void setCategory(String category) {
			this.category = category;
		}
		public String getCategoryLabel() {
			return categoryLabel;
		}
		public void setCategoryLabel(String categoryLabel) {
			this.categoryLabel = categoryLabel;
		}
		public String getTitle() {
			return title;
		}
		public void setTitle(String title) {
			this.title = title;
		}
		public Date getCreatedAt() {
			return createdAt;
		}
		public void setCreatedAt(Date createdAt) {
			this.createdAt = createdAt;
		}
    }
 
    public static class ChatItemVO {

        private int chatroomNum;
        private int partnerNum;
        private String partnerName;
        private String partnerProfileImage;
        private String boardTitle;

        // 최근 메시지 미리보기
        private String preview;

        // 최근 메시지 시간 라벨
        private String timeLabel;

        // 읽지 않은 메시지 수
        private int unreadCount;

        // 미읽음 강조 여부
        private boolean alarm;

        // 최근 메시지가 내가 보낸 메시지인지 여부
        private boolean mineLastMessage;

        public int getChatroomNum() {
            return chatroomNum;
        }

        public void setChatroomNum(int chatroomNum) {
            this.chatroomNum = chatroomNum;
        }

        public int getPartnerNum() {
            return partnerNum;
        }

        public void setPartnerNum(int partnerNum) {
            this.partnerNum = partnerNum;
        }

        public String getPartnerName() {
            return partnerName;
        }

        public void setPartnerName(String partnerName) {
            this.partnerName = partnerName;
        }

        public String getPartnerProfileImage() {
            return partnerProfileImage;
        }

        public void setPartnerProfileImage(String partnerProfileImage) {
            this.partnerProfileImage = partnerProfileImage;
        }

        public String getBoardTitle() {
            return boardTitle;
        }

        public void setBoardTitle(String boardTitle) {
            this.boardTitle = boardTitle;
        }

        public String getPreview() {
            return preview;
        }

        public void setPreview(String preview) {
            this.preview = preview;
        }

        public String getTimeLabel() {
            return timeLabel;
        }

        public void setTimeLabel(String timeLabel) {
            this.timeLabel = timeLabel;
        }

        public int getUnreadCount() {
            return unreadCount;
        }

        public void setUnreadCount(int unreadCount) {
            this.unreadCount = unreadCount;
        }

        public boolean isAlarm() {
            return alarm;
        }

        public void setAlarm(boolean alarm) {
            this.alarm = alarm;
        }

        public boolean isMineLastMessage() {
            return mineLastMessage;
        }

        public void setMineLastMessage(boolean mineLastMessage) {
            this.mineLastMessage = mineLastMessage;
        }
    }
 
    public static class AlarmVO {
    	private int     notificationNum;
        private String  emText;
        private String  bodyText;
        private String  timeLabel;
        private boolean unread; // true = 안 읽음, false = 읽음

        public int getNotificationNum() {
            return notificationNum;
        }

        public void setNotificationNum(int notificationNum) {
            this.notificationNum = notificationNum;
        }

        public String getEmText() {
            return emText;
        }

        public void setEmText(String emText) {
            this.emText = emText;
        }

        public String getBodyText() {
            return bodyText;
        }

        public void setBodyText(String bodyText) {
            this.bodyText = bodyText;
        }

        public String getTimeLabel() {
            return timeLabel;
        }

        public void setTimeLabel(String timeLabel) {
            this.timeLabel = timeLabel;
        }

        public boolean isUnread() {
            return unread;
        }

        public void setUnread(boolean unread) {
            this.unread = unread;
        }
    }

    // ═══ getter/setter ═══
    
	public String getNickname() {
		return nickname;
	}

	public void setNickname(String nickname) {
		this.nickname = nickname;
	}

	public String getTierLabel() {
		return tierLabel;
	}

	public void setTierLabel(String tierLabel) {
		this.tierLabel = tierLabel;
	}

	public String getPrimaryPosition() {
		return primaryPosition;
	}

	public void setPrimaryPosition(String primaryPosition) {
		this.primaryPosition = primaryPosition;
	}

	public MyClubVO getMyClub() {
		return myClub;
	}

	public void setMyClub(MyClubVO myClub) {
		this.myClub = myClub;
	}

	public int getPlayedCount() {
		return playedCount;
	}

	public void setPlayedCount(int playedCount) {
		this.playedCount = playedCount;
	}

	public int getWinCount() {
		return winCount;
	}

	public void setWinCount(int winCount) {
		this.winCount = winCount;
	}

	public int getDrawCount() {
		return drawCount;
	}

	public void setDrawCount(int drawCount) {
		this.drawCount = drawCount;
	}

	public int getLoseCount() {
		return loseCount;
	}

	public void setLoseCount(int loseCount) {
		this.loseCount = loseCount;
	}

	public int getWinRate() {
		return winRate;
	}

	public void setWinRate(int winRate) {
		this.winRate = winRate;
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

	public List<MatchItemVO> getMatches() {
		return matches;
	}

	public void setMatches(List<MatchItemVO> matches) {
		this.matches = matches;
	}

	public List<MyPostVO> getMyPosts() {
		return myPosts;
	}

	public void setMyPosts(List<MyPostVO> myPosts) {
		this.myPosts = myPosts;
	}

	public List<ChatItemVO> getChats() {
		return chats;
	}

	public void setChats(List<ChatItemVO> chats) {
		this.chats = chats;
	}

	public int getMannerScore() {
		return mannerScore;
	}

	public void setMannerScore(int mannerScore) {
		this.mannerScore = mannerScore;
	}

	public int getPointBalance() {
		return pointBalance;
	}

	public void setPointBalance(int pointBalance) {
		this.pointBalance = pointBalance;
	}

	public String getTierProgressNote() {
		return tierProgressNote;
	}

	public void setTierProgressNote(String tierProgressNote) {
		this.tierProgressNote = tierProgressNote;
	}

	public List<AlarmVO> getRecentAlarms() {
		return recentAlarms;
	}

	public void setRecentAlarms(List<AlarmVO> recentAlarms) {
		this.recentAlarms = recentAlarms;
	}

	public String getProfileImage() {
		return profileImage;
	}

	public void setProfileImage(String profileImage) {
		this.profileImage = profileImage;
	}
    
    
    
}
 