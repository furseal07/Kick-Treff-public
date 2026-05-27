package kr.community.vo;

import java.util.Date;

public class CommunityCommentVO {

    private long commentNum;
    private long boardNum;
    private long userNum;
    private Long clubNum;
    private String content;
    private Date createdAt;
    private Date updatedAt;

    // 화면 출력용
    private String nickname;
    private String profileImage;

    public long getCommentNum() {
        return commentNum;
    }

    public void setCommentNum(long commentNum) {
        this.commentNum = commentNum;
    }

    public long getBoardNum() {
        return boardNum;
    }

    public void setBoardNum(long boardNum) {
        this.boardNum = boardNum;
    }

    public long getUserNum() {
        return userNum;
    }

    public void setUserNum(long userNum) {
        this.userNum = userNum;
    }

    public Long getClubNum() {
        return clubNum;
    }

    public void setClubNum(Long clubNum) {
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
     * JSP에서 ${comment.comment_num} 형태로 접근할 수 있게 snake_case getter 제공
     */
    public long getComment_num() {
        return commentNum;
    }

    public long getBoard_num() {
        return boardNum;
    }

    public long getUser_num() {
        return userNum;
    }

    public Long getClub_num() {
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