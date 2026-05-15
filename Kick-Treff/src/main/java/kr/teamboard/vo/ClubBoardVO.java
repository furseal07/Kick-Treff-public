package kr.teamboard.vo;

import java.sql.Date;

/**
 * 클럽 전용 게시판 게시글 VO
 *
 * DB 테이블: post
 *
 * category:
 * 1 = 자유
 * 2 = 공지사항
 * 3 = 전술토론
 *
 * 삭제 정책:
 * - 팀 게시판은 soft delete가 아니라 물리 삭제
 * - 따라서 status 필드는 사용하지 않음
 */
public class ClubBoardVO {

    public static final int CATEGORY_FREE = 1;
    public static final int CATEGORY_NOTICE = 2;
    public static final int CATEGORY_TACTIC = 3;

    private int boardNum;
    private int userNum;
    private int clubNum;
    private int category;
    private String title;
    private String content;
    private int viewCount;
    private Date createdAt;
    private Date updatedAt;

    private String image1;
    private String image2;
    private String image3;

    // 화면 출력용
    private String nickname;
    private String profileImage;
    private String clubName;
    private int commentCount;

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

    public String getImage1() {
        return image1;
    }

    public void setImage1(String image1) {
        this.image1 = image1;
    }

    public String getImage2() {
        return image2;
    }

    public void setImage2(String image2) {
        this.image2 = image2;
    }

    public String getImage3() {
        return image3;
    }

    public void setImage3(String image3) {
        this.image3 = image3;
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

    public String getClubName() {
        return clubName;
    }

    public void setClubName(String clubName) {
        this.clubName = clubName;
    }

    public int getCommentCount() {
        return commentCount;
    }

    public void setCommentCount(int commentCount) {
        this.commentCount = commentCount;
    }

    /*
     * JSP에서 ${board.board_num}처럼 snake_case로 접근하는 경우를 대비한 getter.
     * 기존 JSP 스타일이 camelCase면 없어도 되지만, 프로젝트 내 혼용 가능성이 있어서 둔다.
     */
    public int getBoard_num() {
        return boardNum;
    }

    public int getUser_num() {
        return userNum;
    }

    public int getClub_num() {
        return clubNum;
    }

    public int getView_count() {
        return viewCount;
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

    public String getClub_name() {
        return clubName;
    }

    public int getComment_count() {
        return commentCount;
    }

    public String getCategoryName() {
        if (category == CATEGORY_NOTICE) {
            return "공지사항";
        }
        if (category == CATEGORY_TACTIC) {
            return "전술토론";
        }
        return "자유";
    }

    public boolean isNotice() {
        return category == CATEGORY_NOTICE;
    }

    public boolean isTactic() {
        return category == CATEGORY_TACTIC;
    }

    public boolean isFree() {
        return category == CATEGORY_FREE;
    }
}