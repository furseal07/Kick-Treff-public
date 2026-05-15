package kr.teamboard.vo;

import java.sql.Date;

/**
 * 클럽 전용 게시판 댓글 VO
 *
 * DB 테이블: comments
 *
 * 삭제 정책:
 * - 팀 게시판 댓글은 soft delete가 아니라 물리 삭제
 * - 따라서 status 필드는 사용하지 않음
 */
public class ClubBoardCommentVO {

    private int commentNum;
    private int boardNum;
    private int userNum;
    private int clubNum;
    private String content;
    private Date createdAt;
    private Date updatedAt;

    // 화면 출력용
    private String nickname;
    private String profileImage;

    public int getCommentNum() {
        return commentNum;
    }

    public void setCommentNum(int commentNum) {
        this.commentNum = commentNum;
    }

    public int getBoardNum() {
        return boardNum;
    }

    public void setBoardNum(int boardNum) {
        this.boardNum = boardNum;
    }

    public int getUserNum() {
        return userNum;
    }

    public void setUserNum(int userNum) {
        this.userNum = userNum;
    }

    public int getClubNum() {
        return clubNum;
    }

    public void setClubNum(int clubNum) {
        this.clubNum = clubNum;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }


    public Date getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Date createdAt) {
        this.createdAt = createdAt;
    }

    public Date getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(Date updatedAt) {
        this.updatedAt = updatedAt;
    }

    public String getNickname() {
        return nickname;
    }

    public void setNickname(String nickname) {
        this.nickname = nickname;
    }

    public String getProfileImage() {
        return profileImage;
    }

    public void setProfileImage(String profileImage) {
        this.profileImage = profileImage;
    }

    /*
     * JSP에서 ${comment.comment_num}처럼 snake_case로 접근하는 경우를 대비한 getter.
     */
    public int getComment_num() {
        return commentNum;
    }

    public int getBoard_num() {
        return boardNum;
    }

    public int getUser_num() {
        return userNum;
    }

    public int getClub_num() {
        return clubNum;
    }

    public Date getCreated_at() {
        return createdAt;
    }

    public Date getUpdated_at() {
        return updatedAt;
    }

    public String getProfile_image() {
        return profileImage;
    }
}