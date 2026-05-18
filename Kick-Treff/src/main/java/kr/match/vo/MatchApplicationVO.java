package kr.match.vo;

import java.sql.Date;

public class MatchApplicationVO {
	private long apply_num;
	private long match_num;
	private long club_num;
	private int status;
	private Date applied_at;		//신청일
	private Date processed_at;		//확정일
	
	// 화면 출력용
    private String match_title;
    private int match_status;
    private Date res_date;
    private String res_time;
    private String stadium_name;

    private String applicant_club_name;
    private String applicant_club_photo;
    
    
    //내가 신청한 매치 조회용
    private String home_name;
    private String home_photo;
    private String away_name;
    private String away_photo;

    
    
	
    
	public String getHome_name() {
		return home_name;
	}
	public void setHome_name(String home_name) {
		this.home_name = home_name;
	}
	public String getHome_photo() {
		return home_photo;
	}
	public void setHome_photo(String home_photo) {
		this.home_photo = home_photo;
	}
	public String getAway_name() {
		return away_name;
	}
	public void setAway_name(String away_name) {
		this.away_name = away_name;
	}
	public String getAway_photo() {
		return away_photo;
	}
	public void setAway_photo(String away_photo) {
		this.away_photo = away_photo;
	}
	public String getMatch_title() {
		return match_title;
	}
	public void setMatch_title(String match_title) {
		this.match_title = match_title;
	}
	public int getMatch_status() {
		return match_status;
	}
	public void setMatch_status(int match_status) {
		this.match_status = match_status;
	}
	public Date getRes_date() {
		return res_date;
	}
	public void setRes_date(Date res_date) {
		this.res_date = res_date;
	}
	public String getRes_time() {
		return res_time;
	}
	public void setRes_time(String res_time) {
		this.res_time = res_time;
	}
	public String getStadium_name() {
		return stadium_name;
	}
	public void setStadium_name(String stadium_name) {
		this.stadium_name = stadium_name;
	}
	public String getApplicant_club_name() {
		return applicant_club_name;
	}
	public void setApplicant_club_name(String applicant_club_name) {
		this.applicant_club_name = applicant_club_name;
	}
	public String getApplicant_club_photo() {
		return applicant_club_photo;
	}
	public void setApplicant_club_photo(String applicant_club_photo) {
		this.applicant_club_photo = applicant_club_photo;
	}
	public long getApply_num() {
		return apply_num;
	}
	public void setApply_num(long apply_num) {
		this.apply_num = apply_num;
	}
	public long getMatch_num() {
		return match_num;
	}
	public void setMatch_num(long match_num) {
		this.match_num = match_num;
	}
	public long getClub_num() {
		return club_num;
	}
	public void setClub_num(long club_num) {
		this.club_num = club_num;
	}
	public int getStatus() {
		return status;
	}
	public void setStatus(int status) {
		this.status = status;
	}
	public Date getApplied_at() {
		return applied_at;
	}
	public void setApplied_at(Date applied_at) {
		this.applied_at = applied_at;
	}
	public Date getProcessed_at() {
		return processed_at;
	}
	public void setProcessed_at(Date processed_at) {
		this.processed_at = processed_at;
	}
	
	
}
