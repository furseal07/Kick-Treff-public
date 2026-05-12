create sequence users_seq;
create sequence user_position_seq;
create sequence clubs_seq;
create sequence club_join_requests_seq;
create sequence stadiums_seq;
create sequence stadium_reservations_seq;
create sequence matches_seq;
create sequence match_applications_seq;
create sequence match_attendance_seq;
create sequence match_results_seq;
create sequence match_player_records_seq;
create sequence mom_votes_seq;
create sequence manner_votes_seq;
create sequence match_reviews_seq;
create sequence post_seq;
create sequence comments_seq;
create sequence point_item_seq;
create sequence point_transaction_seq;
create sequence member_item_seq;
create sequence notice_seq;
create sequence inquiry_seq;
create sequence report_seq;
create sequence notification_seq;
create sequence zboard_chatroom_seq;
create sequence zboard_chat_seq;


create table USERS(
	user_num number not null,
	login_id varchar2(20) UNIQUE not null,
	passwd varchar2(255) not null,
	name varchar2(50) not null,
	nickname varchar2(30) UNIQUE not null,
	email varchar2(100) UNIQUE not null,
	phone varchar2(15) not null,
	gender number(1) not null,
	birth_date date not null,
	zipcode varchar2(5) not null,
	address_basic varchar2(200) not null,
	address_detail varchar2(400) not null,
	profile_image varchar2(400),
	role number(1) default 1 not null,
	status number(1) default 1 not null,
	tier_score number(5) default 0 not null,
	point_balance number(10) default 0 not null,
	suspended_until date,
	last_login_at date,
	created_at date default sysdate not null,
	updated_at date,
	constraint USERS_pk primary key (user_num)
);


CREATE TABLE User_Position (
    position_num NUMBER PRIMARY KEY not null,
    user_num     NUMBER(5) not null,
    position     NUMBER(1) not null,
    is_primary   NUMBER(1) DEFAULT 1 not null,
    created_at    DATE DEFAULT SYSDATE not null,

    CONSTRAINT USER_POSITION_fk FOREIGN KEY (user_num) REFERENCES USERS (user_num)
);

create table clubs(
	club_num number primary key not null,
	user_num number not null,
	name varchar2(50) unique not null,
	region varchar2(400) not null,		--수정 20 -> 400으로
	tier_score number(4) default 0 not null,
	descri varchar2(4000) not null,
	max_number number(2) not null,
	created_at date default sysdate not null,
	photo varchar2(400),
	status number(1) default 1 not null,
	updated_at date,d
	
	constraint clubs_fk foreign key (user_num) references USERS (user_num)
);


create table clubs_member(
	clubs_num number not null,
	user_num number not null,
	created_at date default sysdate not null,
	status number(1) default 1 not null,
	role number(1) default 1 not null,
	
	constraint clubs_member_fk1 foreign key (clubs_num) references clubs (club_num),
	constraint clubs_member_fk2 foreign key (user_num) references users (user_num)
);




create table club_join_requests (
    request_id      number not null,
    user_num        number not null,
    club_num        number not null,
    status          number(1) default 1 not null,
    requested_at    date default sysdate not null,
    processed_at    date,
    reject_reason   varchar2(4000),
    request_message varchar2(4000),
    constraint club_join_requests_pk primary key (request_id),
    constraint club_join_requests_fk1 foreign key (club_num) references clubs (club_num),
    constraint club_join_requests_fk2 foreign key (user_num) references users (user_num)
);



create table stadiums (
    stadium_num  number(5) not null,
    name         varchar2(100) not null,
    address      varchar2(400) not null,
    photo        varchar2(4000) not null,
    status       number(1) default 1 not null,
    descri         varchar2(4000),
    phone        varchar2(15) not null,
    s_type         number(1) not null,
    open_time    number(2) not null,
    close_time   number(2) not null,
    fee          number(7) not null,
    user_num	 number,
    constraint stadiums_pk primary key (stadium_num),
    constraint stadiums_fk1 foreign key (user_num) references USERS (user_num)
);



create table stadium_reservations (
    res_num      number(5) not null,
    stadium_num  number not null,
    user_num     number not null,
    res_date     date not null,
    res_time     varchar2(50) not null,
    status       number(1) not null,			--수정 default 1로
    ref_num      number(2),
    constraint stadium_reservations_pk primary key (res_num),
    constraint stadium_reservations_fk1 foreign key (stadium_num) references stadiums (stadium_num),
    constraint stadium_reservations_fk2 foreign key (user_num) references users (user_num)
);




create table matches (
    match_num    number(5) not null,
    user_num     number(5) not null,
    res_num      number(5) not null,
    status       number(1) default 1 not null,
    home_num     number(5) not null,
    away_num     number(5),
    pnum         number(2) not null,
    match_title  varchar2(100) not null,
    tier         number(1) default 1 not null,
    ref_num     number,
    
    constraint matches_pk primary key (match_num),
    constraint matches_fk1 foreign key (user_num) references users (user_num),
    constraint matches_fk2 foreign key (res_num) references stadium_reservations (res_num),
    constraint matches_fk3 foreign key (home_num) references clubs (club_num),
    constraint matches_fk4 foreign key (away_num) references clubs (club_num),
    constraint matches_fk5 foreign key (ref_num) references USERS (user_num)
);



create table match_applications (
    apply_num    number not null,
    match_num    number(5) not null,
    club_num     number(5) not null,
    status       number(1) default 1 not null,
    applied_at   date default sysdate not null,
    processed_at date,
    constraint match_applications_pk primary key (apply_num),
    constraint match_applications_fk1 foreign key (match_num) references matches (match_num),
    constraint match_applications_fk2 foreign key (club_num) references clubs (club_num)
);


create table match_attendance (
    roster_num   number not null,
    match_num    number(5) not null,
    club_num     number(5) not null,
    user_num     number(5) not null,
    status       number(1) default 1 not null,
    constraint match_attendance_pk primary key (roster_num),
    constraint match_attendance_fk1 foreign key (match_num) references matches (match_num),
    constraint match_attendance_fk2 foreign key (club_num) references clubs (club_num),
    constraint match_attendance_fk3 foreign key (user_num) references users (user_num)
);


create table match_results (
    result_num   number not null,
    match_num    number(5) not null,
    home_score   number(2) default 0 not null,
    away_score   number(2) default 0 not null,
    win_club     number(5),
    recorded_by  number not null,
    created_at  date default sysdate not null,
    constraint match_results_pk primary key (result_num),
    constraint match_results_fk1 foreign key (match_num) references matches (match_num),
    constraint match_results_fk2 foreign key (win_club) references clubs (club_num),
    constraint match_results_fk3 foreign key (recorded_by) references USERS (user_num)
);



create table match_player_records (
    record_num   number not null,
    match_num    number(5) not null,
    user_num     number(5) not null,
    goal         number(2) default 0,
    assist       number(2) default 0,
    yellow_cards number(2) default 0,
    red_cards    number(2) default 0,
    created_at     date default sysdate not null,
    constraint match_player_records_pk primary key (record_num),
    constraint match_player_records_fk1 foreign key (match_num) references matches (match_num),
    constraint match_player_records_fk2 foreign key (user_num) references users (user_num)
);


create table mom_votes (
    vote_id        number(5) not null,
    match_num      number(5) not null,
    user_num       number(5) not null,
    target_user_num number(5) not null,
    created_at     date default sysdate not null,
    constraint mom_votes_pk primary key (vote_id),
    constraint mom_votes_fk1 foreign key (match_num) references matches (match_num),
    constraint mom_votes_fk2 foreign key (user_num) references users (user_num),
    constraint mom_votes_fk3 foreign key (target_user_num) references users (user_num)
);


create table manner_votes (
    manner_id      number(5) not null,
    match_num      number(5) not null,
    voter_id       number(5) not null,
    target_user_id number(5) not null,
    created_at     date default sysdate not null,
    constraint manner_votes_pk primary key (manner_id),
    constraint manner_votes_fk1 foreign key (match_num) references matches (match_num),
    constraint manner_votes_fk2 foreign key (voter_id) references users (user_num),
    constraint manner_votes_fk3 foreign key (target_user_id) references users (user_num)
);


create table match_reviews (
    review_num      number(5) not null,
    match_num       number(5) not null,
    user_num        number(5) not null,
    target_club_num number(5) not null,
    rating          number(1) not null,
    content         varchar2(4000),
    created_at      date default sysdate not null,
    constraint match_reviews_pk primary key (review_num),
    constraint match_reviews_fk1 foreign key (match_num) references matches (match_num),
    constraint match_reviews_fk2 foreign key (user_num) references users (user_num),
    constraint match_reviews_fk3 foreign key (target_club_num) references clubs (club_num)
);



create table post (
    board_num   number not null,
    user_num    number not null,
    club_num    number,
    category    number(1) default 1 not null,
    title       varchar2(50) not null,
    content     varchar2(4000) not null,
    view_count  number default 0,
    created_at   date default sysdate not null,
    updated_at  date,
    constraint post_pk primary key (board_num),
    constraint post_fk1 foreign key (user_num) references users (user_num),
    constraint post_fk2 foreign key (club_num) references clubs (club_num)
);


create table comments (
    comment_num  number not null,
    board_num    number not null,
    user_num     number not null,
    club_num     number,
    content      varchar2(4000) not null,
    created_at    date default sysdate not null,
    updated_at    date,
    constraint comment_pk primary key (comment_num),
    constraint comment_fk1 foreign key (board_num) references post (board_num),
    constraint comment_fk2 foreign key (user_num) references users (user_num),
    constraint comment_fk3 foreign key (club_num) references clubs (club_num)
);


create table point_item (
    item_num         number(5) not null,
    item_name        varchar2(50) not null,
    item_description varchar2(2000),
    price_point      number(7) not null,
    status           number(1) default 1 not null,
    constraint point_item_pk primary key (item_num)
);

create table point_transaction (
    transaction_num number(5) not null,
    user_num        number not null,
    point_amount    number(7) not null,
    transaction_type number(1) not null,
    description     varchar2(2000),
    created_at       date default sysdate not null,
    constraint point_transaction_pk primary key (transaction_num),
    constraint point_transaction_fk1 foreign key (user_num) references users (user_num)
);

create table member_item (
    member_item_num number(5) not null,
    item_num        number not null,
    user_num        number not null,
    created_at    date default sysdate not null,
    status          number(1) default 1 not null,
    constraint member_item_pk primary key (member_item_num),
    constraint member_item_fk1 foreign key (item_num) references point_item (item_num),
    constraint member_item_fk2 foreign key (user_num) references users (user_num)
);


create table notice (
    notice_num  number(5) not null,
    title       varchar2(50) not null,
    content     varchar2(4000) not null,
    created_at  date default sysdate not null,
    updated_at   date,
    constraint notice_pk primary key (notice_num)
);


create table inquiry (
    inquiry_num number(5) not null,
    user_num    number not null,
    title       varchar2(50) not null,
    content     varchar2(4000) not null,
    answer      varchar2(4000),
    status      number(1) default 1 not null,
    created_at  date default sysdate not null,
    answer_at   date,
    constraint inquiry_pk primary key (inquiry_num),
    constraint inquiry_fk1 foreign key (user_num) references users (user_num)
);


create table report (
    report_num  number(5) not null,
    user_num    number not null,
    target_id   number not null,
    report_type varchar2(1) not null,
    reason      varchar2(4000) not null,
    status      number(1) default 1 not null,
    created_at  date default sysdate not null,
    response    varchar2(4000),
    processed_at date,
    constraint report_pk primary key (report_num),
    constraint report_fk1 foreign key (user_num) references users (user_num),
    constraint report_fk2 foreign key (target_id) references users (user_num)
);


create table notification (
    notification_num number(5) not null,
    user_num         number not null,
    title            varchar2(50) not null,
    content          varchar2(4000) not null,
    notification_type number(1) not null,
    is_read          number(1) default 0 not null,
    created_at       date default sysdate not null,
    constraint notification_pk primary key (notification_num),
    constraint notification_fk1 foreign key (user_num) references users (user_num)
);



create table zboard_chatroom (
    chatroom_num number(5) not null,
    board_num    number not null,
    writer_num   number not null,
    reader_num   number not null,
    room_date    date default sysdate not null,
    constraint zboard_chatroom_pk primary key (chatroom_num),
    constraint zboard_chatroom_fk1 foreign key (board_num) references post (board_num),
    constraint zboard_chatroom_fk2 foreign key (writer_num) references users (user_num),
    constraint zboard_chatroom_fk3 foreign key (reader_num) references users (user_num)
);


create table zboard_chat (
    chat_num     number(5) not null,
    chatroom_num number not null,
    user_num     number not null,
    message      varchar2(4000) not null,
    chat_date    date default sysdate not null,
    read_check   number(1) default 1 not null,
    constraint zboard_chat_pk primary key (chat_num),
    constraint zboard_chat_fk1 foreign key (chatroom_num) references zboard_chatroom (chatroom_num),
    constraint zboard_chat_fk2 foreign key (user_num) references users (user_num)
);