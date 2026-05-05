package kr.dashboard.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import kr.dashboard.vo.RefDashBoardVO;
import kr.dashboard.vo.RefDashBoardVO.MatchItemVO;
import kr.util.DBUtil;

/**
 * 심판 대시보드 DAO
 *
 * 매치 status 코드 (가정):
 *   1 = 모집중
 *   2 = 확정
 *   3 = 종료
 *   4 = 취소
 *
 * 영역별 분류:
 *   - 기록 입력 대기 : status=2 + 매치 날짜가 과거 + match_results 없음
 *   - 다가오는 매치  : status=2 + 매치 날짜가 미래
 *   - 최근 진행 매치 : status=3 (결과 입력 완료)
 */
public class RefDashBoardDAO {

    // 싱글턴
    private RefDashBoardDAO() {}
    private static RefDashBoardDAO instance = new RefDashBoardDAO();
    public static RefDashBoardDAO getInstance() { 
    	return instance; 
    }


    /** 심판 대시보드 데이터 한 번에 조회 */
    public RefDashBoardVO getDashboard(int refUserNum) throws Exception {
        RefDashBoardVO dashboard = new RefDashBoardVO();

        // 1. 심판 정보 + 총 진행 매치 수
        loadRefereeInfo(refUserNum, dashboard);

        // 2. 영역별 매치 분류
        dashboard.setPendingMatches(loadPendingMatches(refUserNum));
        dashboard.setUpcomingMatches(loadUpcomingMatches(refUserNum));
        dashboard.setCompletedMatches(loadCompletedMatches(refUserNum));

        return dashboard;
    }


    /** 심판 정보 + 총 진행 매치 수 */
    private void loadRefereeInfo(int refUserNum, RefDashBoardVO d) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql =
                "SELECT u.nickname, " +
                "       (SELECT COUNT(*) FROM matches " +
                "         WHERE ref_num = u.user_num AND status = 3) AS total_count " +
                "  FROM USERS u " +
                " WHERE u.user_num = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, refUserNum);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                d.setNickname(rs.getString("nickname"));
                d.setTotalRefereedCount(rs.getInt("total_count"));
            }
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }


    /** 기록 입력 대기 (확정 + 과거 + 결과 없음) */
    private List<MatchItemVO> loadPendingMatches(int refUserNum) throws Exception {
        String sql =
            "SELECT m.match_num, sr.res_date AS match_date, sr.res_time, " +
            "       hc.name AS home_name, ac.name AS away_name, st.name AS venue " +
            "  FROM matches m " +
            "  JOIN stadium_reservations sr ON sr.res_num = m.res_num " +
            "  JOIN stadiums st             ON st.stadium_num = sr.stadium_num " +
            "  JOIN clubs hc                ON hc.club_num = m.home_num " +
            "  LEFT JOIN clubs ac           ON ac.club_num = m.away_num " +
            "  LEFT JOIN match_results mr   ON mr.match_num = m.match_num " +
            " WHERE m.ref_num = ? " +
            "   AND m.status = 2 " +
            "   AND sr.res_date < SYSDATE " +
            "   AND mr.result_num IS NULL " +
            " ORDER BY sr.res_date DESC";

        return queryMatchList(sql, refUserNum, "PENDING");
    }


    /** 다가오는 매치 (확정 + 미래) */
    private List<MatchItemVO> loadUpcomingMatches(int refUserNum) throws Exception {
        String sql =
            "SELECT m.match_num, sr.res_date AS match_date, sr.res_time, " +
            "       hc.name AS home_name, ac.name AS away_name, st.name AS venue " +
            "  FROM matches m " +
            "  JOIN stadium_reservations sr ON sr.res_num = m.res_num " +
            "  JOIN stadiums st             ON st.stadium_num = sr.stadium_num " +
            "  JOIN clubs hc                ON hc.club_num = m.home_num " +
            "  LEFT JOIN clubs ac           ON ac.club_num = m.away_num " +
            " WHERE m.ref_num = ? " +
            "   AND m.status = 2 " +
            "   AND sr.res_date >= SYSDATE " +
            " ORDER BY sr.res_date ASC";

        return queryMatchList(sql, refUserNum, "UPCOMING");
    }


    /** 최근 진행한 매치 (status=3, 결과 있음) — 최근 5건만 */
    private List<MatchItemVO> loadCompletedMatches(int refUserNum) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<MatchItemVO> list = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            String sql =
                "SELECT * FROM ( " +
                "  SELECT m.match_num, sr.res_date AS match_date, sr.res_time, " +
                "         hc.name AS home_name, ac.name AS away_name, st.name AS venue, " +
                "         mr.home_score, mr.away_score " +
                "    FROM matches m " +
                "    JOIN stadium_reservations sr ON sr.res_num = m.res_num " +
                "    JOIN stadiums st             ON st.stadium_num = sr.stadium_num " +
                "    JOIN clubs hc                ON hc.club_num = m.home_num " +
                "    LEFT JOIN clubs ac           ON ac.club_num = m.away_num " +
                "    LEFT JOIN match_results mr   ON mr.match_num = m.match_num " +
                "   WHERE m.ref_num = ? " +
                "     AND m.status = 3 " +
                "   ORDER BY sr.res_date DESC " +
                ") WHERE ROWNUM <= 5";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, refUserNum);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                MatchItemVO m = mapRow(rs, "COMPLETED");
                m.setScoreLabel(rs.getInt("home_score") + ":" + rs.getInt("away_score"));
                list.add(m);
            }
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
        return list;
    }


    /** 공통 쿼리 헬퍼 (Pending/Upcoming용) */
    private List<MatchItemVO> queryMatchList(String sql, int refUserNum, String status) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<MatchItemVO> list = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, refUserNum);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                list.add(mapRow(rs, status));
            }
        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
        return list;
    }


    /** ResultSet → MatchItemVO 변환 */
    private MatchItemVO mapRow(ResultSet rs, String status) throws Exception {
        MatchItemVO m = new MatchItemVO();
        m.setMatchNum(rs.getInt("match_num"));
        Date date = rs.getDate("match_date");
        m.setMatchDate(date);
        m.setWeekday(toWeekday(date));
        m.setTimeLabel(rs.getString("res_time"));
        m.setHomeClubName(rs.getString("home_name"));
        m.setAwayClubName(rs.getString("away_name"));
        m.setVenue(rs.getString("venue"));
        m.setStatus(status);
        return m;
    }


    /** Date → 한글 요일 (월/화/수...) */
    private String toWeekday(Date date) {
        if (date == null) return "";
        return new SimpleDateFormat("E", java.util.Locale.KOREAN).format(date);
    }
}