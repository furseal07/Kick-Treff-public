package kr.notification.vo;

import java.sql.Date;
import java.sql.Timestamp;

public class NotiVO {
	private long notification_num;
	private long user_num;
	private String title;
	private String content;
	private int notification_type;
	private int is_read;
	private Timestamp created_at;
	private String link_url;
	
	public String getLink_url() {
		return link_url;
	}
	public void setLink_url(String link_url) {
		this.link_url = link_url;
	}
	public long getNotification_num() {
		return notification_num;
	}
	public void setNotification_num(long notification_num) {
		this.notification_num = notification_num;
	}
	public long getUser_num() {
		return user_num;
	}
	public void setUser_num(long user_num) {
		this.user_num = user_num;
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
	public int getNotification_type() {
		return notification_type;
	}
	public void setNotification_type(int notification_type) {
		this.notification_type = notification_type;
	}
	public int getIs_read() {
		return is_read;
	}
	public void setIs_read(int is_read) {
		this.is_read = is_read;
	}
	public Timestamp getCreated_at() {
		return created_at;
	}
	public void setCreated_at(Timestamp created_at) {
		this.created_at = created_at;
	}
	
}
