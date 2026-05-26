package kr.community.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.community.vo.MyCommunityPostVO;
import kr.util.DBUtil;

/**
 * 커뮤니티 - 내가 쓴 게시글 DAO
 */
public class MyCommunityPostDAO {

    private static final MyCommunityPostDAO instance = new MyCommunityPostDAO();

    public static MyCommunityPostDAO getInstance() {
        return instance;
    }

    private MyCommunityPostDAO() {}

    public int getMyPostCount(int userNum, String boardType, String keyword) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();
            sql.append("SELECT COUNT(*) ");
            sql.append("  FROM post p ");
            sql.append(" WHERE p.user_num = ? ");

            if ("community".equals(boardType)) {
                sql.append(" AND p.club_num IS NULL ");
            } else if ("team".equals(boardType)) {
                sql.append(" AND p.club_num IS NOT NULL ");
            }

            if (hasKeyword(keyword)) {
                sql.append(" AND LOWER(p.title) LIKE '%' || LOWER(?) || '%' ");
            }

            pstmt = conn.prepareStatement(sql.toString());

            int idx = 0;
            pstmt.setInt(++idx, userNum);

            if (hasKeyword(keyword)) {
                pstmt.setString(++idx, keyword.trim());
            }

            rs = pstmt.executeQuery();

            return rs.next() ? rs.getInt(1) : 0;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    public List<MyCommunityPostVO> getMyPostList(
            int userNum,
            String boardType,
            String keyword,
            int startRow,
            int endRow) throws Exception {

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<MyCommunityPostVO> list = new ArrayList<MyCommunityPostVO>();

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();

            sql.append("SELECT * ");
            sql.append("  FROM ( ");
            sql.append("        SELECT inner_post.*, ROWNUM rnum ");
            sql.append("          FROM ( ");
            sql.append("                SELECT p.board_num, ");
            sql.append("                       p.user_num, ");
            sql.append("                       p.club_num, ");
            sql.append("                       p.category, ");
            sql.append("                       p.title, ");
            sql.append("                       p.content, ");
            sql.append("                       p.view_count, ");
            sql.append("                       p.created_at, ");
            sql.append("                       p.updated_at, ");
            sql.append("                       c.name AS club_name, ");
            sql.append("                       NVL(co.comment_count, 0) AS comment_count ");
            sql.append("                  FROM post p ");
            sql.append("                  LEFT JOIN clubs c ");
            sql.append("                    ON c.club_num = p.club_num ");
            sql.append("                  LEFT JOIN ( ");
            sql.append("                        SELECT board_num, COUNT(*) AS comment_count ");
            sql.append("                          FROM comments ");
            sql.append("                         GROUP BY board_num ");
            sql.append("                  ) co ");
            sql.append("                    ON co.board_num = p.board_num ");
            sql.append("                 WHERE p.user_num = ? ");

            if ("community".equals(boardType)) {
                sql.append(" AND p.club_num IS NULL ");
            } else if ("team".equals(boardType)) {
                sql.append(" AND p.club_num IS NOT NULL ");
            }

            if (hasKeyword(keyword)) {
                sql.append(" AND LOWER(p.title) LIKE '%' || LOWER(?) || '%' ");
            }

            sql.append("                 ORDER BY p.created_at DESC, p.board_num DESC ");
            sql.append("          ) inner_post ");
            sql.append("         WHERE ROWNUM <= ? ");
            sql.append("       ) ");
            sql.append(" WHERE rnum >= ? ");

            pstmt = conn.prepareStatement(sql.toString());

            int idx = 0;
            pstmt.setInt(++idx, userNum);

            if (hasKeyword(keyword)) {
                pstmt.setString(++idx, keyword.trim());
            }

            pstmt.setInt(++idx, endRow);
            pstmt.setInt(++idx, startRow);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                list.add(mapPost(rs));
            }

            return list;

        } finally {
            DBUtil.executeClose(rs, pstmt, conn);
        }
    }

    private MyCommunityPostVO mapPost(ResultSet rs) throws Exception {
        MyCommunityPostVO vo = new MyCommunityPostVO();

        vo.setBoardNum(rs.getInt("board_num"));
        vo.setUserNum(rs.getInt("user_num"));

        int clubNum = rs.getInt("club_num");
        if (!rs.wasNull()) {
            vo.setClubNum(Integer.valueOf(clubNum));
        }

        vo.setCategory(rs.getInt("category"));
        vo.setTitle(rs.getString("title"));
        vo.setContent(rs.getString("content"));
        vo.setViewCount(rs.getInt("view_count"));
        vo.setCreatedAt(rs.getDate("created_at"));
        vo.setUpdatedAt(rs.getDate("updated_at"));
        vo.setClubName(rs.getString("club_name"));
        vo.setCommentCount(rs.getInt("comment_count"));

        return vo;
    }

    private boolean hasKeyword(String keyword) {
        return keyword != null && keyword.trim().length() > 0;
    }
}