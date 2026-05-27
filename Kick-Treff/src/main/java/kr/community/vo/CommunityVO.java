package kr.community.vo;

import java.sql.Date;

public class CommunityVO {

	         
		private long board_num;
		private long user_num;
		private Long club_num;
		private int category;
		private String title;
		private String content;
		private int view_count;
		private Date created_at;
		private Date updated_at;
		private String image1;
		private String image2;
		private String image3;

		/*
		 * ===== 추가 컬럼 =====
		 * 조인해서 화면 출력할 때 사용
		 */

		
		
		private String nickname;
		private String club_name;
		private int comment_count;
		
		
		
		
		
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
		public long getBoard_num() {
			return board_num;
		}
		public void setBoard_num(long board_num) {
			this.board_num = board_num;
		}
		public long getUser_num() {
			return user_num;
		}
		public void setUser_num(long user_num) {
			this.user_num = user_num;
		}
		public Long getClub_num() {
			return club_num;
		}
		public void setClub_num(Long club_num) {
			this.club_num = club_num;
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
		public int getView_count() {
			return view_count;
		}
		public void setView_count(int view_count) {
			this.view_count = view_count;
		}
		public Date getCreated_at() {
			return created_at;
		}
		public void setCreated_at(Date created_at) {
			this.created_at = created_at;
		}
		public Date getUpdated_at() {
			return updated_at;
		}
		public void setUpdated_at(Date updated_at) {
			this.updated_at = updated_at;
		}
		public String getNickname() {
			return nickname;
		}
		public void setNickname(String nickname) {
			this.nickname = nickname;
		}
		public String getClub_name() {
			return club_name;
		}
		public void setClub_name(String club_name) {
			this.club_name = club_name;
		}
	
		public int getComment_count() {
		    return comment_count;
		}

		public void setComment_count(int comment_count) {
		    this.comment_count = comment_count;
		}

		/* camelCase도 같이 제공해서 JSP에서 둘 다 사용 가능하게 */
		public int getCommentCount() {
		    return comment_count;
		}

		public void setCommentCount(int commentCount) {
		    this.comment_count = commentCount;
		}
}
