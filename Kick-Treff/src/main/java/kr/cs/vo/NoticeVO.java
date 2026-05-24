package kr.cs.vo;

import java.sql.Date;

public class NoticeVO {

	private int notice_num;
	private String title;
	private String content;
	private Date created_at;
	private Date updated_at;
	private int view_count;
	private int status;
	
	
	public int getNotice_num() {
		return notice_num;
	}
	public void setNotice_num(int notice_num) {
		this.notice_num = notice_num;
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
	public Date getCreated_at() {
		return created_at;
	}
	public void setCreated_at(Date create_at) {
		this.created_at = create_at;
	}
	public Date getUpdated_at() {
		return updated_at;
	}
	public void setUpdated_at(Date updated_at) {
		this.updated_at = updated_at;
	}
	public int getView_count() {
		return view_count;
	}
	public void setView_count(int view_count) {
		this.view_count = view_count;
	}
	public int getStatus() {
		return status;
	}
	public void setStatus(int status) {
		this.status = status;
	}
	
	/* JSP에서 notice.noticeNum, notice.createdAt 형태도 쓸 수 있게 호환 getter 추가 */
	public int getNoticeNum() {
	    return notice_num;
	}

	public java.sql.Date getCreatedAt() {
	    return created_at;
	}

	public java.sql.Date getUpdatedAt() {
	    return updated_at;
	}

	public int getViewCount() {
	    return view_count;
	}
	
}
