package kr.community.vo;

import java.sql.Date;

/**
 * 커뮤니티 - 내가 쓴 게시글 목록 VO
 *
 * post.club_num IS NULL     -> 통합 자유게시판 글
 * post.club_num IS NOT NULL -> 클럽 게시판 글
 */
public class MyCommunityPostVO {

    private int boardNum;
    private int userNum;
    private Integer clubNum;

    private int category;
    private String title;
    private String content;
    private int viewCount;
    private int commentCount;

    private Date createdAt;
    private Date updatedAt;

    private String clubName;

    public int getBoardNum() {
        return boardNum;
    }

    public void setBoardNum(int boardNum) {
        this.boardNum = boardNum;
    }

    public int getBoard_num() {
        return boardNum;
    }

    public void setBoard_num(int boardNum) {
        this.boardNum = boardNum;
    }

    public int getUserNum() {
        return userNum;
    }

    public void setUserNum(int userNum) {
        this.userNum = userNum;
    }

    public Integer getClubNum() {
        return clubNum;
    }

    public void setClubNum(Integer clubNum) {
        this.clubNum = clubNum;
    }

    public Integer getClub_num() {
        return clubNum;
    }

    public void setClub_num(Integer clubNum) {
        this.clubNum = clubNum;
    }

    public int getCategory() {
        return category;
    }

    public void setCategory(int category) {
        this.category = category;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }


    public int getViewCount() {
        return viewCount;
    }

    public void setViewCount(int viewCount) {
        this.viewCount = viewCount;
    }

    public int getView_count() {
        return viewCount;
    }

    public void setView_count(int viewCount) {
        this.viewCount = viewCount;
    }

    public int getCommentCount() {
        return commentCount;
    }

    public void setCommentCount(int commentCount) {
        this.commentCount = commentCount;
    }

    public int getComment_count() {
        return commentCount;
    }

    public void setComment_count(int commentCount) {
        this.commentCount = commentCount;
    }

    public Date getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Date createdAt) {
        this.createdAt = createdAt;
    }

    public Date getCreated_at() {
        return createdAt;
    }

    public void setCreated_at(Date createdAt) {
        this.createdAt = createdAt;
    }

    public Date getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(Date updatedAt) {
        this.updatedAt = updatedAt;
    }

    public Date getUpdated_at() {
        return updatedAt;
    }

    public void setUpdated_at(Date updatedAt) {
        this.updatedAt = updatedAt;
    }

    public String getClubName() {
        return clubName;
    }

    public void setClubName(String clubName) {
        this.clubName = clubName;
    }

    public boolean isTeamPost() {
        return clubNum != null && clubNum.intValue() > 0;
    }

    public String getBoardType() {
        return isTeamPost() ? "team" : "community";
    }

    public String getBoardTypeLabel() {
        return isTeamPost() ? "클럽 게시판" : "자유게시판";
    }

    public String getBoardTypeCssClass() {
        return isTeamPost() ? "cm-cat-team" : "cm-cat-community";
    }

    public String getCategoryLabel() {
        if (isTeamPost()) {
            if (category == 2) {
                return "팀 공지";
            }
            if (category == 3) {
                return "전술";
            }
            return "팀 자유";
        }

        if (category == 1) {
            return "팀원 모집";
        }
        if (category == 2) {
            return "정보";
        }
        if (category == 3) {
            return "경기 후기";
        }
        return "자유";
    }

    public String getCategoryCssClass() {
        if (isTeamPost()) {
            if (category == 2) {
                return "cm-cat-notice";
            }
            if (category == 3) {
                return "cm-cat-info";
            }
            return "cm-cat-all";
        }

        if (category == 1) {
            return "cm-cat-recruit";
        }
        if (category == 2) {
            return "cm-cat-info";
        }
        if (category == 3) {
            return "cm-cat-review";
        }
        return "cm-cat-all";
    }

    /**
     * JSP에서 ${ctx}${post.detailPath} 형태로 사용.
     */
    public String getDetailPath() {
        if (isTeamPost()) {
            return "/user/team/board/detail.do?club_num="
                    + clubNum
                    + "&board_num="
                    + boardNum;
        }

        return "/com/community/detail.do?board_num=" + boardNum;
    }

    public String getPreview() {
        if (content == null) {
            return "";
        }

        String text = content
                .replaceAll("<[^>]*>", "")
                .replace("&nbsp;", " ")
                .replaceAll("\\s+", " ")
                .trim();

        if (text.length() > 70) {
            return text.substring(0, 70) + "...";
        }

        return text;
    }
}