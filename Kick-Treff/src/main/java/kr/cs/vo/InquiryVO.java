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
	
	
}
