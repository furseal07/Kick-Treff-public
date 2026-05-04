package kr.dashboard.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.dashboard.vo.DashBoardVO;
import kr.dashboard.vo.DashBoardVO.AlarmVO;
import kr.dashboard.vo.DashBoardVO.MyClubVO;
import kr.dashboard.vo.DashBoardVO.MyPostVO;
import kr.util.DBUtil;

/**
 * 사용자 대시보드 DAO (깡통 버전)
 *
 * - 회원/클럽/게시글/알림 만 DB에서 가져옴
 * - 매치/채팅 등은 Action에서 더미로 채움 (다른 팀원 도메인이라 미정)
 */
public class DashBoardDAO {

    // 싱글턴 패턴
    private DashBoardDAO() {}
    private static DashBoardDAO instance = new DashBoardDAO();
    public static DashBoardDAO getInstance() { 
    	return instance; 
    	}

    /**
     * 대시보드용 데이터 한 번에 조회
     * @param userNum 로그인 사용자 user_num
     */
    public DashBoardVO getDashboard(int userNum) throws Exception {
        DashBoardVO dashboard = new DashBoardVO();

        // 1. 회원 정보 + 내 클럽
        loadUserAndClub(userNum, dashboard);

        // 2. 내가 쓴 게시글 (최근 5건)
        dashboard.setMyPosts(loadMyPosts(userNum));

        // 3. 알림 (최근 4건)
        dashboard.setRecentAlarms(loadAlarms(userNum));

        return dashboard;
    }


    /** 회원 정보 + 내 클럽 (welcome banner + 하단 통계 일부) */
    private void loadUserAndClub(int userNum, DashBoardVO d) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            // USERS와 clubs를 LEFT JOIN (소속 없을 수도 있으니까 LEFT)
            String sql =
                "SELECT u.nickname, u.tier_score, u.point_balance, " +
                "       c.club_num, c.name AS club_name, c.region, " +
                "       cm.role AS member_role " +
                "  FROM USERS u " +
                "  LEFT JOIN clubs_member cm ON cm.user_num = u.user_num AND cm.status = 1 " +
                "  LEFT JOIN clubs c ON c.club_num = cm.clubs_num " +
                " WHERE u.user_num = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                d.setNickname(rs.getString("nickname"));

                // 티어 점수 → 라벨 변환 (간단 매핑)
                int tierScore = rs.getInt("tier_score");
                d.setTierLabel(tierScoreToLabel(tierScore));

                // 매너점수, 포인트 (깡통이라 임시로 매너점수=38 고정, 포인트는 실제값)
                d.setMannerScore(38);
                d.setPointBalance(rs.getInt("point_balance"));

                // 주포지션은 깡통 단계라 일단 고정
                d.setPrimaryPosition("MF");

                // 내 클럽
                int clubNum = rs.getInt("club_num");
                if (!rs.wasNull()) {
                    MyClubVO club = new MyClubVO();
                    club.setClubNum(clubNum);
                    club.setClubName(rs.getString("club_name"));
                    club.setRegion(rs.getString("region"));
                    // 클럽 내 역할: 1=일반, 2=클럽장 (예시 코드)
                    int memberRole = rs.getInt("member_role");
                    club.setRoleLabel(memberRole == 2 ? "CAPTAIN" : "MEMBER");
                    d.setMyClub(club);
                }
            }
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }


    /** 내가 쓴 게시글 최근 5건 */
    private List<MyPostVO> loadMyPosts(int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<MyPostVO> list = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            String sql =
                "SELECT * FROM ( " +
                "  SELECT board_num, category, title, created_at " +
                "    FROM post WHERE user_num = ? " +
                "   ORDER BY created_at DESC " +
                ") WHERE ROWNUM <= 5";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                MyPostVO p = new MyPostVO();
                p.setBoardNum(rs.getInt("board_num"));

                // 카테고리 매핑 (1=자유, 2=공지, 3=팀)
                int cat = rs.getInt("category");
                String catCode  = (cat == 2) ? "NOTICE" : (cat == 3) ? "TEAM" : "FREE";
                String catLabel = (cat == 2) ? "공지사항" : (cat == 3) ? "팀 게시판" : "자유게시판";
                p.setCategory(catCode);
                p.setCategoryLabel(catLabel);

                p.setTitle(rs.getString("title"));
                p.setCreatedAt(rs.getDate("created_at"));
                list.add(p);
            }
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
        return list;
    }


    /** 알림 최근 4건 */
    private List<AlarmVO> loadAlarms(int userNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<AlarmVO> list = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            String sql =
                "SELECT * FROM ( " +
                "  SELECT notification_num, title, content, is_read, created_at " +
                "    FROM notification WHERE user_num = ? " +
                "   ORDER BY created_at DESC " +
                ") WHERE ROWNUM <= 4";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userNum);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                AlarmVO a = new AlarmVO();
                a.setNotificationNum(rs.getInt("notification_num"));
                a.setEmText(rs.getString("title"));
                a.setBodyText(rs.getString("content"));
                a.setNew(rs.getInt("is_read") == 0);
                // 시간 표시는 깡통 단계라 임시
                a.setTimeLabel(rs.getInt("is_read") == 0 ? "방금 전" : "어제");
                list.add(a);
            }
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
        return list;
    }


    /** 티어 점수 → 라벨 (임시 임계값) */
    private String tierScoreToLabel(int score) {
        if (score >= 200) return "DIAMOND";
        if (score >= 150) return "PLATINUM";
        if (score >= 100) return "GOLD";
        if (score >= 50)  return "SILVER";
        if (score >= 1)   return "BRONZE";
        return "UNRANKED";
    }
}