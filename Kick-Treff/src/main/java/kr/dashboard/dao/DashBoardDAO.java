package kr.dashboard.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.chat.dao.ChatDAO;
import kr.chat.vo.ChatRoomListVO;
import kr.dashboard.vo.DashBoardVO;
import kr.dashboard.vo.DashBoardVO.AlarmVO;
import kr.dashboard.vo.DashBoardVO.ChatItemVO;
import kr.dashboard.vo.DashBoardVO.MatchItemVO;
import kr.dashboard.vo.DashBoardVO.MyClubVO;
import kr.dashboard.vo.DashBoardVO.MyPostVO;
import kr.util.DBUtil;

public class DashBoardDAO {

    private static DashBoardDAO instance = new DashBoardDAO();

    public static DashBoardDAO getInstance() {
        return instance;
    }

    private DashBoardDAO() {}

    public DashBoardVO getDashboard(int userNum) throws Exception {
    	DashBoardVO d = new DashBoardVO();

        setEmptyValue(d);

        loadUserAndClub(userNum, d);
        loadPerformance(userNum, d);

        d.setMatches(loadUpcomingMatches(userNum));
        d.setMyPosts(loadMyPosts(userNum));
        d.setRecentAlarms(loadAlarms(userNum));

        // 최근 채팅 5건
        d.setChats(loadDashboardChats(userNum));

        return d;
    }

    /**
     * DB 데이터가 없는 경우의 안전 기본값.
     * 이 값은 화면용 fallback이고, 실제 데이터가 있으면 아래 조회 메서드에서 덮어쓴다.
     */
    private void setEmptyValue(DashBoardVO d) {
        d.setNickname("KICKER");
        d.setTierLabel("UNRANKED");
        d.setPrimaryPosition("미설정");
        d.setMyClub(null);

        d.setPlayedCount(0);
        d.setWinCount(0);
        d.setDrawCount(0);
        d.setLoseCount(0);
        d.setWinRate(0);
        d.setGoalCount(0);
        d.setAssistCount(0);
        d.setMomCount(0);
        d.setMannerScore(0);
        d.setPointBalance(0);
        d.setTierProgressNote("경기 데이터가 없습니다.");

        d.setMatches(new ArrayList<MatchItemVO>());
        d.setChats(new ArrayList<ChatItemVO>());
        d.setMyPosts(new ArrayList<MyPostVO>());
        d.setRecentAlarms(new ArrayList<AlarmVO>());
    }

    /**
     * 회원 기본 정보 + 주 포지션 + 소속 클럽 조회
     */
    private void loadUserAndClub(int userNum, DashBoardVO d) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        String sql = null;

        try {
            conn = DBUtil.getConnection();

            sql =   "SELECT * FROM ( " +
            	    "  SELECT u.nickname, " +
            	    "         u.profile_image, " +
            	    "         u.tier_score, " +
            	    "         u.point_balance, " +
            	    "         up.position AS primary_position, " +
            	    "         c.club_num, " +
            	    "         c.name AS club_name, " +
            	    "         c.region, " +
            	    "         c.photo AS club_photo, " +
            	    "         cm.role AS member_role " +
            	    "    FROM USERS u " +
            	    "    LEFT JOIN User_Position up " +
            	    "      ON up.user_num = u.user_num " +
            	    "     AND up.is_primary = 1 " +
            	    "    LEFT JOIN clubs_member cm " +
            	    "      ON cm.user_num = u.user_num " +
            	    "     AND cm.status = 1 " +
            	    "    LEFT JOIN clubs c " +
            	    "      ON c.club_num = cm.clubs_num " +
            	    "     AND c.status <> 3 " +
            	    "   WHERE u.user_num = ? " +
            	    "     AND u.status = 1 " +
            	    "   ORDER BY cm.role DESC NULLS LAST, cm.clubs_num DESC NULLS LAST " +
            	    ") WHERE ROWNUM = 1";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                String nickname = rs.getString("nickname");

                if (nickname != null && nickname.trim().length() > 0) {
                    d.setNickname(nickname);
                }
                
                d.setNickname(rs.getString("nickname"));
                d.setProfileImage(rs.getString("profile_image"));

                int tierScore = rs.getInt("tier_score");
                d.setTierLabel(tierScoreToLabel(tierScore));

                d.setPointBalance(rs.getInt("point_balance"));

                int position = rs.getInt("primary_position");

                if (!rs.wasNull()) {
                    d.setPrimaryPosition(positionToLabel(position));
                }

                int clubNum = rs.getInt("club_num");

                if (!rs.wasNull()) {
                    MyClubVO club = new MyClubVO();

                    club.setClubNum(clubNum);
                    club.setClubName(rs.getString("club_name"));
                    club.setRegion(rs.getString("region"));
                    club.setClubPhoto(rs.getString("club_photo"));

                    int memberRole = rs.getInt("member_role");
                    club.setRoleLabel(memberRole == 2 ? "CAPTAIN" : "MEMBER");

                    d.setMyClub(club);
                }
            }

        }catch(Exception e) { 
        	throw new Exception(e);
        }finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 내 성과 요약.
     *
     * playedCount / 승무패:
     * - match_attendance 기준으로 사용자가 참여한 완료 경기 집계
     *
     * goal / assist:
     * - match_player_records 기준 합산
     *
     * mom:
     * - mom_votes에서 target_user_num이 나인 경우 개수
     *
     * mannerScore:
     * - manner_votes에서 target_user_id가 나인 경우 개수
     */
    private void loadPerformance(int userNum, DashBoardVO d) throws Exception {
        loadWinDrawLose(userNum, d);
        loadGoalAssist(userNum, d);
        loadMomCount(userNum, d);
        loadMannerScore(userNum, d);

        if (d.getPlayedCount() > 0) {
            int winRate = (int)Math.round((d.getWinCount() * 100.0) / d.getPlayedCount());
            d.setWinRate(winRate);
            d.setTierProgressNote("완료 경기 기준으로 집계되었습니다.");
        } else {
            d.setWinRate(0);
            d.setTierProgressNote("완료된 경기 기록이 없습니다.");
        }
    }

    private void loadWinDrawLose(int userNum, DashBoardVO d) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        String sql = null;

        try {
            conn = DBUtil.getConnection();

            sql = "SELECT COUNT(*) AS played_count, " +
                    "       NVL(SUM(CASE WHEN mr.win_club = ma.club_num THEN 1 ELSE 0 END), 0) AS win_count, " +
                    "       NVL(SUM(CASE WHEN mr.home_score = mr.away_score THEN 1 ELSE 0 END), 0) AS draw_count, " +
                    "       NVL(SUM(CASE WHEN mr.home_score <> mr.away_score " +
                    "                 AND (mr.win_club IS NULL OR mr.win_club <> ma.club_num) THEN 1 ELSE 0 END), 0) AS lose_count " +
                    "  FROM match_attendance ma " +
                    "  JOIN matches m ON m.match_num = ma.match_num " +
                    "  JOIN match_results mr ON mr.match_num = m.match_num " +
                    " WHERE ma.user_num = ? " +
                    "   AND ma.status = 2 " +
                    "   AND m.status = 3";
            
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                d.setPlayedCount(rs.getInt("played_count"));
                d.setWinCount(rs.getInt("win_count"));
                d.setDrawCount(rs.getInt("draw_count"));
                d.setLoseCount(rs.getInt("lose_count"));
            }
        }catch(Exception e) { 
        	throw new Exception(e);
        }finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    private void loadGoalAssist(int userNum, DashBoardVO d) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        String sql = null;

        try {
            conn = DBUtil.getConnection();

            sql ="""
            		SELECT NVL(SUM(goal), 0) AS goal_count, NVL(SUM(assist), 0) AS assist_count 
            		FROM match_player_records 
            		WHERE user_num = ?
            		""";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                d.setGoalCount(rs.getInt("goal_count"));
                d.setAssistCount(rs.getInt("assist_count"));
            }
        }catch(Exception e) { 
        	throw new Exception(e);
        }finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }
    
    /**
     * MOM 선정 횟수.
     *
     * 단순 득표수가 아니라,
     * 경기별 최다 득표자 1명을 MOM으로 선정한 뒤
     * 그 선수가 로그인 사용자인 경기 수를 센다.
     *
     * mom_votes
     * - match_num: 경기 번호
     * - user_num: 투표한 사용자
     * - target_user_num: 투표 받은 사용자
     *
     * matches.status
     * - 3 = 경기 완료
     */
    private void loadMomCount(int userNum, DashBoardVO d) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        String sql = null;

        try {
            conn = DBUtil.getConnection();

            sql ="SELECT COUNT(*) " +
                    "  FROM ( " +
                    "        SELECT match_num, target_user_num " +
                    "          FROM ( " +
                    "                SELECT v.match_num, " +
                    "                       v.target_user_num, " +
                    "                       v.vote_count, " +
                    "                       ROW_NUMBER() OVER ( " +
                    "                           PARTITION BY v.match_num " +
                    "                           ORDER BY v.vote_count DESC, v.target_user_num ASC " +
                    "                       ) AS rn " +
                    "                  FROM ( " +
                    "                        SELECT mv.match_num, " +
                    "                               mv.target_user_num, " +
                    "                               COUNT(*) AS vote_count " +
                    "                          FROM mom_votes mv " +
                    "                          JOIN matches m " +
                    "                            ON m.match_num = mv.match_num " +
                    "                         WHERE m.status = 3 " +
                    "                         GROUP BY mv.match_num, mv.target_user_num " +
                    "                       ) v " +
                    "               ) " +
                    "         WHERE rn = 1 " +
                    "           AND target_user_num = ? " +
                    "       )";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                d.setMomCount(rs.getInt(1));
            }
        }catch(Exception e) { 
        	throw new Exception(e);
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    private void loadMannerScore(int userNum, DashBoardVO d) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        String sql = null;

        try {
            conn = DBUtil.getConnection();

            sql = """
            		SELECT COUNT(*) FROM manner_votes WHERE target_user_id = ?
            		""";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                d.setMannerScore(rs.getInt(1));
            }
        }catch(Exception e) { 
        	throw new Exception(e);
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    /**
     * 예정 경기 5건.
     */
    private List<MatchItemVO> loadUpcomingMatches(int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<MatchItemVO> list = new ArrayList<MatchItemVO>();
        String sql = null;

        try {
            conn = DBUtil.getConnection();

            sql ="SELECT * FROM ( " +
                    "  SELECT m.match_num, " +
                    "         sr.res_date, " +
                    "         sr.res_time, " +
                    "         s.name AS stadium_name, " +
                    "         hc.name AS home_name, " +
                    "         ac.name AS away_name " +
                    "    FROM match_attendance ma " +
                    "    JOIN matches m ON m.match_num = ma.match_num " +
                    "    JOIN stadium_reservations sr ON sr.res_num = m.res_num " +
                    "    JOIN stadiums s ON s.stadium_num = sr.stadium_num " +
                    "    JOIN clubs hc ON hc.club_num = m.home_num " +
                    "    LEFT JOIN clubs ac ON ac.club_num = m.away_num " +
                    "   WHERE ma.user_num = ? " +
                    "     AND ma.status = 2 " +
                    "     AND m.status = 2 " +
                    "     AND sr.res_date >= TRUNC(SYSDATE) " +
                    "   ORDER BY sr.res_date ASC, sr.res_time ASC " +
                    ") WHERE ROWNUM <= 5";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                MatchItemVO match = new MatchItemVO();

                match.setMatchNum(rs.getInt("match_num"));
                match.setMatchDate(rs.getDate("res_date"));
                match.setWeekday("");
                match.setTimeLabel(rs.getString("res_time"));

                String homeName = rs.getString("home_name");
                String awayName = rs.getString("away_name");

                if (awayName == null || awayName.trim().length() == 0) {
                    awayName = "상대 모집중";
                }

                match.setTeamsLine(homeName + " vs " + awayName);
                match.setVenue(rs.getString("stadium_name"));
                match.setStatus("UPCOMING");
                match.setScoreLabel("");

                list.add(match);
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return list;
    }

    private List<MyPostVO> loadMyPosts(int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<MyPostVO> list = new ArrayList<MyPostVO>();
        String sql = null;

        try {
            conn = DBUtil.getConnection();

            sql ="""
            		SELECT * FROM (SELECT board_num, club_num, category, title, created_at FROM post 
            							  WHERE user_num = ? ORDER BY created_at DESC, board_num DESC 
            					  ) WHERE ROWNUM <= 5
            		""";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                MyPostVO p = new MyPostVO();

                p.setBoardNum(rs.getInt("board_num"));
                p.setTitle(rs.getString("title"));
                p.setCreatedAt(rs.getDate("created_at"));

                int clubNum = rs.getInt("club_num");
                boolean teamPost = !rs.wasNull();

                int cat = rs.getInt("category");

                if (teamPost) {
                    p.setCategory("TEAM");

                    if (cat == 2) {
                        p.setCategoryLabel("팀 공지");
                    } else if (cat == 3) {
                        p.setCategoryLabel("팀 전술");
                    } else {
                        p.setCategoryLabel("팀 자유");
                    }
                } else {
                    p.setCategory("FREE");

                    if (cat == 1) {
                        p.setCategoryLabel("팀원 모집");
                    } else if (cat == 2) {
                        p.setCategoryLabel("정보");
                    } else if (cat == 3) {
                        p.setCategoryLabel("경기 후기");
                    } else {
                        p.setCategoryLabel("자유");
                    }
                }

                list.add(p);
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return list;
    }
    
    /**
     * 사용자 대시보드 최근 채팅 5건 조회
     *
     * ChatDAO의 채팅방 목록 조회 결과를 대시보드용 ChatItemVO로 변환한다.
     * - 최근 메시지순
     * - 최대 5건
     * - 읽지 않은 메시지 수 포함
     * - 내가 보낸 마지막 메시지 여부 표시
     */
    private List<ChatItemVO> loadDashboardChats(int userNum) throws Exception {

        List<ChatItemVO> list = new ArrayList<ChatItemVO>();

        // 1~5번 row만 조회
        List<ChatRoomListVO> rooms = ChatDAO.getInstance().getChatRoomList(
                userNum,
                "",       // unreadFilter: 전체
                null,     // keyword: 없음
                "latest", // 최근 메시지순
                1,
                5
        );

        for (ChatRoomListVO room : rooms) {
            ChatItemVO item = new ChatItemVO();

            item.setChatroomNum(room.getChatroomNum());
            item.setPartnerNum(room.getPartnerNum());
            item.setPartnerName(room.getPartnerNickname());
            item.setPartnerProfileImage(room.getPartnerProfileImage());
            item.setBoardTitle(room.getBoardTitle());

            item.setUnreadCount(room.getUnreadCount());
            item.setAlarm(room.getUnreadCount() > 0);

            boolean mineLastMessage =
                    room.isHasMessage()
                    && room.getLastSenderNum() == userNum;

            item.setMineLastMessage(mineLastMessage);

            String preview = room.getLastMessagePreview();

            if (preview == null || preview.trim().length() == 0) {
                preview = "아직 메시지가 없습니다.";
            }

            if (mineLastMessage) {
                preview = "나: " + preview;
            }

            item.setPreview(preview);

            String timeLabel = room.getLastMessageTimeLabel();

            if (timeLabel == null || timeLabel.trim().length() == 0) {
                timeLabel = room.getRoomDateLabel();
            }

            item.setTimeLabel(timeLabel);

            list.add(item);
        }

        return list;
    }

    private List<AlarmVO> loadAlarms(int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<AlarmVO> list = new ArrayList<AlarmVO>();

        try {
            conn = DBUtil.getConnection();

            String sql =
                "SELECT * FROM ( " +
                "  SELECT notification_num, " +
                "         title, " +
                "         content, " +
                "         is_read, " +
                "         TO_CHAR(created_at, 'MM/DD HH24:MI') AS time_label " +
                "    FROM notification " +
                "   WHERE user_num = ? " +
                "   ORDER BY created_at DESC, notification_num DESC " +
                ") WHERE ROWNUM <= 5";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                AlarmVO a = new AlarmVO();

                a.setNotificationNum(rs.getInt("notification_num"));
                a.setEmText(rs.getString("title"));
                a.setBodyText(rs.getString("content"));
                a.setUnread(rs.getInt("is_read") == 0);
                a.setTimeLabel(rs.getString("time_label"));

                list.add(a);
            }

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }

        return list;
    }

    //티어 스코어를 티어 등급으로 변환
    private String tierScoreToLabel(int score) {
        if (score >= 300) {
            return "DIAMOND";
        }

        if (score >= 100) {
            return "PLATINUM";
        }

        if (score >= 16) {
            return "GOLD";
        }

        if (score >= 6) {
            return "SILVER";
        }

        if (score >= 1) {
            return "BRONZE";
        }

        return "UNRANKED";
    }
    
    //포지션
    private String positionToLabel(int position) {
        switch (position) {
            case 1:
                return "GK";
            case 2:
                return "DF";
            case 3:
                return "MF";
            case 4:
                return "FW";
            default:
                return "미설정";
        }
    }
}