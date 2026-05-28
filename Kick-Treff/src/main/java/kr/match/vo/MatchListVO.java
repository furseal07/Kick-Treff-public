package kr.match.vo;

import java.sql.Date;

public class MatchListVO {
	//matches
	private long match_num;		//매치 고유 번호
	private long user_num;		//개설자 회원 번호
	private long res_num;		//구장 예약 번호
	private String match_title;	//매치 제목
	private int status;			//매치 상태 (1:모집중 2:모집마감 3:경기 완료 4:취소
	private long home_num;		//방장의 팀 번호
	private long away_num;		//상대 팀 번호
	private int pnum;			//모집 인원
	private int tier;			//티어
	private long ref_num;		//심판 고유 번호
	
	//stadium_reservation
	private Date res_date;		//예약 날짜
	private String res_time;	//예약 시간
	
	//stadium
	private int s_type;			//축구/풋살
	private String stadiumName;	//구장 이름	name
	private String address;		//구장 주소
	
	//clubs
	private String home_name;	//홈 팀 이름
	private String away_name;	//상대 팀 이름
	private String home_photo;	//홈 클럽 사진
	private String away_photo;	//어웨이 클럽 사진
	
	//match_attendance
	private int my_attendance_status;	//참가 여부 상태
	private int attendance_count;		//참가인원
	
	//매치 점수
	private int home_score; // 홈팀 점수
	private int away_score; // 상대팀 점수
	
	private String win_name;
	
	private int can_record;		//경기 기록가능?
	
	// 메인 경기 일정 표시용
	private String mainStatusLabel; // 예정 / 진행중 / 종료 / 취소
	private String mainStatusClass; // upcoming / live / done / cancel
	
	
	//경기 결과 조회용
	private Long win_club;

	private Integer my_club_score;
	private Integer my_user_score;
	private String result_text;
	
	private int has_result;
	// 현재 로그인한 팀의 이 매치 신청 상태
	// 0 = 신청 없음
	// 1 = 신청중
	// 2 = 승인됨
	// 3 = 거절됨
	// 4 = 취소됨
	private int my_application_status;
	
	public int getMy_application_status() {
	    return my_application_status;
	}

	public void setMy_application_status(int my_application_status) {
	    this.my_application_status = my_application_status;
	}

	/*
	 * 목록 JSP에서 쓰기 편한 보조 메서드
	 * 신청중/승인됨 상태면 이미 신청한 경기로 본다.
	 */
	public boolean isAlreadyApplied() {
	    return my_application_status == 1 || my_application_status == 2;
	}
	
	public int getHas_result() {
		return has_result;
	}
	
	public void setHas_result(int has_result) {
		this.has_result = has_result;
	}
	
	public Long getWin_club() {
		return win_club;
	}
	public void setWin_club(Long win_club) {
		this.win_club = win_club;
	}
	public Integer getMy_club_score() {
		return my_club_score;
	}
	public void setMy_club_score(Integer my_club_score) {
		this.my_club_score = my_club_score;
	}
	public Integer getMy_user_score() {
		return my_user_score;
	}
	public void setMy_user_score(Integer my_user_score) {
		this.my_user_score = my_user_score;
	}
	public String getResult_text() {
		return result_text;
	}
	public void setResult_text(String result_text) {
		this.result_text = result_text;
	}
	public int getCan_record() {
		return can_record;
	}
	public void setCan_record(int can_record) {
		this.can_record = can_record;
	}
	public String getWin_name() {
		return win_name;
	}
	public void setWin_name(String win_name) {
		this.win_name = win_name;
	}
	public void setAway_score(int away_score) {
		this.away_score = away_score;
	}
	public int getHome_score() {
		return home_score;
	}
	public void setHome_score(int home_score) {
		this.home_score = home_score;
	}
	public int getAway_score() {
		return away_score;
	}
	
	public int getAttendance_count() {
		return attendance_count;
	}
	public void setAttendance_count(int attendance_count) {
		this.attendance_count = attendance_count;
	}
	public int getMy_attendance_status() {
		return my_attendance_status;
	}
	public void setMy_attendance_status(int my_attendance_status) {
		this.my_attendance_status = my_attendance_status;
	}
	public String getAddress() {
		return address;
	}
	public void setAddress(String address) {
		this.address = address;
	}
	public long getMatch_num() {
		return match_num;
	}
	public void setMatch_num(long match_num) {
		this.match_num = match_num;
	}
	public long getUser_num() {
		return user_num;
	}
	public void setUser_num(long user_num) {
		this.user_num = user_num;
	}
	public long getRes_num() {
		return res_num;
	}
	public void setRes_num(long res_num) {
		this.res_num = res_num;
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
	public int getPnum() {
		return pnum;
	}
	public void setPnum(int pnum) {
		this.pnum = pnum;
	}
	public int getTier() {
		return tier;
	}
	public void setTier(int tier) {
		this.tier = tier;
	}
	public long getRef_num() {
		return ref_num;
	}
	public void setRef_num(long ref_num) {
		this.ref_num = ref_num;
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
	public int getS_type() {
		return s_type;
	}
	public void setS_type(int s_type) {
		this.s_type = s_type;
	}
	public String getStadiumName() {
		return stadiumName;
	}
	public void setStadiumName(String stadiumName) {
		this.stadiumName = stadiumName;
	}
	public String getHome_name() {
		return home_name;
	}
	public void setHome_name(String home_name) {
		this.home_name = home_name;
	}
	public String getAway_name() {
		return away_name;
	}
	public void setAway_name(String away_name) {
		this.away_name = away_name;
	}
	public String getHome_photo() {
		return home_photo;
	}
	public void setHome_photo(String home_photo) {
		this.home_photo = home_photo;
	}
	public String getAway_photo() {
		return away_photo;
	}
	public void setAway_photo(String away_photo) {
		this.away_photo = away_photo;
	}
	public String getMainStatusLabel() {
		return mainStatusLabel;
	}
	public void setMainStatusLabel(String mainStatusLabel) {
		this.mainStatusLabel = mainStatusLabel;
	}
	public String getMainStatusClass() {
		return mainStatusClass;
	}
	public void setMainStatusClass(String mainStatusClass) {
		this.mainStatusClass = mainStatusClass;
	}	
	
	public String getTierLabel() {
	    switch (tier) {
	        case 1: return "BRONZE";
	        case 2: return "SILVER";
	        case 3: return "GOLD";
	        case 4: return "PLATINUM";
	        case 5: return "DIAMOND";
	        default: return "UNRANKED";
	    }
	}

	public String getTierClass() {
	    switch (tier) {
	        case 1: return "bronze";
	        case 2: return "silver";
	        case 3: return "gold";
	        case 4: return "platinum";
	        case 5: return "diamond";
	        default: return "unranked";
	    }
	}
}
