package kr.match.vo;

import java.sql.Date;
import java.util.List;

public class MatchDetailVO {
	private long    match_num;
	private long	user_num;
    private String  match_title;
    private int     status;         // 1:모집중 2:모집마감 3:경기완료 4:취소
    private int     tier;
    private int     pnum;
    private long    home_num;
    private long    away_num;       // 0이면 상대 미확정

    // ── stadium_reservations ───────────────────────
    private Date    res_date;
    private String  res_time;

    // ── stadiums ───────────────────────────────────
    private String  stadium_name;
    private String  address;
    private String  stadium_phone;
    private int     stadium_fee;
    private int     s_type;         // 1:풋살 2:축구

    // ── clubs ──────────────────────────────────────
    private String  home_name;
    private String  home_photo;
    private String  away_name;      // null 가능
    private String  away_photo;     // null 가능

    // ── users ──────────────────────────────────────
    private String  host_nickname;
    private String  ref_nickname;   // null 가능 (심판 미배정)

    // ── match_results (완료 경기만 값 있음) ─────────
    private Integer home_score;     // Integer = null 가능
    private Integer away_score;
    private String  win_name;       // null = 무승부 or 미완료

    // ── 참가 인원 리스트 ───────────────────────────
    private List<MatchAttendanceVO> homeAttendList;
    private List<MatchAttendanceVO> awayAttendList;
    
    
    
    
	public long getUser_num() {
		return user_num;
	}
	public void setUser_num(long user_num) {
		this.user_num = user_num;
	}
	public long getMatch_num() {
		return match_num;
	}
	public void setMatch_num(long match_num) {
		this.match_num = match_num;
	}
	public String getMatch_title() {
		return match_title;
	}
	public void setMatch_title(String match_title) {
		this.match_title = match_title;
	}
	public int getStatus() {
		return status;
	}
	public void setStatus(int status) {
		this.status = status;
	}
	public int getTier() {
		return tier;
	}
	public void setTier(int tier) {
		this.tier = tier;
	}
	public int getPnum() {
		return pnum;
	}
	public void setPnum(int pnum) {
		this.pnum = pnum;
	}
	public long getHome_num() {
		return home_num;
	}
	public void setHome_num(long home_num) {
		this.home_num = home_num;
	}
	public long getAway_num() {
		return away_num;
	}
	public void setAway_num(long away_num) {
		this.away_num = away_num;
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
	public String getAddress() {
		return address;
	}
	public void setAddress(String address) {
		this.address = address;
	}
	public String getStadium_phone() {
		return stadium_phone;
	}
	public void setStadium_phone(String stadium_phone) {
		this.stadium_phone = stadium_phone;
	}
	public int getStadium_fee() {
		return stadium_fee;
	}
	public void setStadium_fee(int stadium_fee) {
		this.stadium_fee = stadium_fee;
	}
	public int getS_type() {
		return s_type;
	}
	public void setS_type(int s_type) {
		this.s_type = s_type;
	}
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
	public String getHost_nickname() {
		return host_nickname;
	}
	public void setHost_nickname(String host_nickname) {
		this.host_nickname = host_nickname;
	}
	public String getRef_nickname() {
		return ref_nickname;
	}
	public void setRef_nickname(String ref_nickname) {
		this.ref_nickname = ref_nickname;
	}
	public Integer getHome_score() {
		return home_score;
	}
	public void setHome_score(Integer home_score) {
		this.home_score = home_score;
	}
	public Integer getAway_score() {
		return away_score;
	}
	public void setAway_score(Integer away_score) {
		this.away_score = away_score;
	}
	public String getWin_name() {
		return win_name;
	}
	public void setWin_name(String win_name) {
		this.win_name = win_name;
	}
	public List<MatchAttendanceVO> getHomeAttendList() {
		return homeAttendList;
	}
	public void setHomeAttendList(List<MatchAttendanceVO> homeAttendList) {
		this.homeAttendList = homeAttendList;
	}
	public List<MatchAttendanceVO> getAwayAttendList() {
		return awayAttendList;
	}
	public void setAwayAttendList(List<MatchAttendanceVO> awayAttendList) {
		this.awayAttendList = awayAttendList;
	}
    
    

}
