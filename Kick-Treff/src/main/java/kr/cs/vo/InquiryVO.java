package kr.cs.vo;

import java.sql.Date;

public class InquiryVO {

	private Long inquiry_num;
	private Long user_num;
	private String title;
	private String content;
	private String answer;
	private int status;
	private Date created_at;
	private Date answer_at;
	
	private String nickname;
	private int inquiry_type;
	private String image1;
	private String image2;
	private String image3;
	
	public String getNickname() {
		return nickname;
	}
	public void setNickname(String nickname) {
		this.nickname = nickname;
	}
	public Date getAnswer_at() {
		return answer_at;
	}
	public String getTitle() {
		return title;
	}
	public void setTitle(String title) {
		this.title = title;
	}
	public long getInquiry_num() {
		return inquiry_num;
	}
	public void setInquiry_num(long inquiry_num) {
		this.inquiry_num = inquiry_num;
	}
	public long getUser_num() {
		return user_num;
	}
	public void setUser_num(long user_num) {
		this.user_num = user_num;
	}
	public String getContent() {
		return content;
	}
	public void setContent(String content) {
		this.content = content;
	}
	public String getAnswer() {
		return answer;
	}
	public void setAnswer(String answer) {
		this.answer = answer;
	}
	public int getStatus() {
		return status;
	}
	public void setStatus(int status) {
		this.status = status;
	}
	public Date getCreated_at() {
		return created_at;
	}
	public void setCreated_at(Date created_at) {
		this.created_at = created_at;
	}
	public Date getAnswered_at() {
		return answer_at;
	}
	public void setAnswer_at(Date answered_at) {
		this.answer_at = answered_at;
	}
	public int getInquiry_type() {
		return inquiry_type;
	}
	public void setInquiry_type(int inquiry_type) {
		this.inquiry_type = inquiry_type;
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
	public void setInquiry_num(Long inquiry_num) {
		this.inquiry_num = inquiry_num;
	}
	public void setUser_num(Long user_num) {
		this.user_num = user_num;
	}
	
	public String getInquiryTypeLabel() {
		if(inquiry_type == 1) return "계정 관련";
		if(inquiry_type == 2) return "경기 관련";
		if(inquiry_type == 3) return "버그 신고";
		return "기타";
	}
	
	public String getStatusLabel() {
		if(status == 1) return "답변 대기";
		if(status == 2) return "답변 완료";
		if(status == 3) return "삭제됨";
		return "미정";
	}
}
