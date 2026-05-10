-- ============================================================
-- KICK-TREFF Dummy Data Script - EXACT DDL VERSION
-- 기준: 사용자가 제공한 CREATE TABLE / CREATE SEQUENCE SQL
-- 실행 대상: Oracle SQL Developer
-- 기본 로그인 테스트 비밀번호: Test1234!
-- id : dash01,dashleader / pw : pass1234
-- 주의: 개발/시연 DB 기준. 아래 스크립트는 관련 테이블 데이터를 전체 삭제 후 재삽입합니다.
-- ============================================================

SET DEFINE OFF;
SET SERVEROUTPUT ON;
ALTER SESSION SET NLS_DATE_FORMAT = 'YYYY-MM-DD HH24:MI:SS';

-- 오류 발생 시 현재 트랜잭션 롤백
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK;

PROMPT 0. CLEANUP - FK 역순 데이터 삭제
DELETE FROM ZBOARD_CHAT;
DELETE FROM ZBOARD_CHATROOM;
DELETE FROM COMMENTS;
DELETE FROM POST;
DELETE FROM NOTIFICATION;
DELETE FROM REPORT;
DELETE FROM INQUIRY;
DELETE FROM NOTICE;
DELETE FROM MEMBER_ITEM;
DELETE FROM POINT_TRANSACTION;
DELETE FROM POINT_ITEM;
DELETE FROM MATCH_REVIEWS;
DELETE FROM MANNER_VOTES;
DELETE FROM MOM_VOTES;
DELETE FROM MATCH_PLAYER_RECORDS;
DELETE FROM MATCH_RESULTS;
DELETE FROM MATCH_ATTENDANCE;
DELETE FROM MATCH_APPLICATIONS;
DELETE FROM MATCHES;
DELETE FROM STADIUM_RESERVATIONS;
DELETE FROM STADIUMS;
DELETE FROM CLUB_JOIN_REQUESTS;
DELETE FROM CLUBS_MEMBER;
DELETE FROM CLUBS;
DELETE FROM USER_POSITION;
DELETE FROM USERS;

PROMPT 1. INSERT DUMMY DATA

PROMPT - USERS
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (1, 'admin01', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '관리자', '킥트레프관리자', 'admin@kicktreff.test', '010-0000-0001', 1, TO_DATE('1990-01-01','YYYY-MM-DD'), '06123', '서울 강남구 테헤란로', '관리자센터', '/uploads/profile/admin01.png', 9, 1, 0, 0, NULL, TO_DATE('2026-05-09 09:10:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-17 09:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (2, 'ref_lee', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '이준호', '강남심판', 'ref.lee@kicktreff.test', '010-1000-0002', 1, TO_DATE('1988-03-12','YYYY-MM-DD'), '06236', '서울 강남구 역삼동', '101호', '/uploads/profile/ref_lee.png', 3, 1, 0, 0, NULL, TO_DATE('2026-05-09 08:20:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-18 10:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (3, 'ref_kim', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '김도윤', '상암심판', 'ref.kim@kicktreff.test', '010-1000-0003', 1, TO_DATE('1985-08-04','YYYY-MM-DD'), '03925', '서울 마포구 월드컵북로', '202호', '/uploads/profile/ref_kim.png', 3, 1, 0, 0, NULL, TO_DATE('2026-05-08 21:30:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-18 10:05:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (4, 'ref_park', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '박서준', '성남심판', 'ref.park@kicktreff.test', '010-1000-0004', 1, TO_DATE('1992-11-22','YYYY-MM-DD'), '13494', '경기 성남시 분당구', '303호', '/uploads/profile/ref_park.png', 3, 1, 0, 0, NULL, TO_DATE('2026-05-07 19:40:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-18 10:10:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (5, 'taeo_cap', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '강태오', '태오캡틴', 'user05@kicktreff.test', '010-2000-0005', 1, TO_DATE('1994-02-14','YYYY-MM-DD'), '06018', '서울 강남구 압구정로', '501호', '/uploads/profile/user05.png', 1, 1, 132, 30000, NULL, TO_DATE('2026-05-09 11:10:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-19 09:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (6, 'minjae_df', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '김민재', '철벽민재', 'user06@kicktreff.test', '010-2000-0006', 1, TO_DATE('1993-07-01','YYYY-MM-DD'), '06019', '서울 강남구 논현로', '602호', '/uploads/profile/user06.png', 1, 1, 98, 12000, NULL, TO_DATE('2026-05-09 10:25:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-19 09:05:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (7, 'seojun_mf', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '이서준', '패스마스터', 'user07@kicktreff.test', '010-2000-0007', 1, TO_DATE('1996-05-30','YYYY-MM-DD'), '06020', '서울 강남구 삼성로', '703호', '/uploads/profile/user07.png', 1, 1, 86, 5000, NULL, TO_DATE('2026-05-08 20:10:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-19 09:10:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (8, 'haneul_gk', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '정하늘', '선방하늘', 'user08@kicktreff.test', '010-2000-0008', 2, TO_DATE('1998-12-03','YYYY-MM-DD'), '06021', '서울 강남구 도산대로', '804호', '/uploads/profile/user08.png', 1, 1, 74, 18000, NULL, TO_DATE('2026-05-08 18:40:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-19 09:15:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (9, 'light_kang', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '한지훈', '번개리더', 'user09@kicktreff.test', '010-2000-0009', 1, TO_DATE('1991-04-11','YYYY-MM-DD'), '06132', '서울 강남구 선릉로', '901호', '/uploads/profile/user09.png', 1, 1, 214, 52000, NULL, TO_DATE('2026-05-09 07:50:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-19 09:20:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (10, 'speed10', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '박민수', '스피드민수', 'user10@kicktreff.test', '010-2000-0010', 1, TO_DATE('1995-09-07','YYYY-MM-DD'), '06133', '서울 강남구 봉은사로', '1001호', '/uploads/profile/user10.png', 1, 1, 186, 15000, NULL, TO_DATE('2026-05-08 22:05:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-19 09:25:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (11, 'dribble11', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '최유진', '드리블유진', 'user11@kicktreff.test', '010-2000-0011', 2, TO_DATE('1997-01-18','YYYY-MM-DD'), '06134', '서울 강남구 학동로', '1101호', '/uploads/profile/user11.png', 1, 1, 109, 8000, NULL, TO_DATE('2026-05-08 17:20:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-19 09:30:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (12, 'keeper12', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '윤도현', '번개골리', 'user12@kicktreff.test', '010-2000-0012', 1, TO_DATE('1990-06-21','YYYY-MM-DD'), '06135', '서울 강남구 언주로', '1201호', '/uploads/profile/user12.png', 1, 1, 64, 3000, NULL, TO_DATE('2026-05-06 12:30:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-19 09:35:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (13, 'blue_leader', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '오지환', '블루캡틴', 'user13@kicktreff.test', '010-2000-0013', 1, TO_DATE('1992-10-02','YYYY-MM-DD'), '13495', '경기 성남시 분당구 정자동', '1301호', '/uploads/profile/user13.png', 1, 1, 148, 22000, NULL, TO_DATE('2026-05-09 09:45:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-19 09:40:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (14, 'blue_df14', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '백승호', '블루수비', 'user14@kicktreff.test', '010-2000-0014', 1, TO_DATE('1995-02-26','YYYY-MM-DD'), '13496', '경기 성남시 분당구 수내동', '1401호', '/uploads/profile/user14.png', 1, 1, 91, 7000, NULL, TO_DATE('2026-05-07 23:10:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-19 09:45:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (15, 'blue_mf15', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '송하린', '하린패서', 'user15@kicktreff.test', '010-2000-0015', 2, TO_DATE('1999-08-19','YYYY-MM-DD'), '13497', '경기 성남시 분당구 서현동', '1501호', '/uploads/profile/user15.png', 1, 1, 77, 6000, NULL, TO_DATE('2026-05-06 20:00:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-19 09:50:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (16, 'blue_fw16', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '문태준', '태준슛', 'user16@kicktreff.test', '010-2000-0016', 1, TO_DATE('1994-12-29','YYYY-MM-DD'), '13498', '경기 성남시 분당구 야탑동', '1601호', '/uploads/profile/user16.png', 1, 1, 124, 11000, NULL, TO_DATE('2026-05-08 13:25:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-19 09:55:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (17, 'orange17', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '서강준', '오렌지리더', 'user17@kicktreff.test', '010-2000-0017', 1, TO_DATE('1993-03-09','YYYY-MM-DD'), '04050', '서울 마포구 홍대입구역', '1701호', '/uploads/profile/user17.png', 1, 1, 52, 4000, NULL, TO_DATE('2026-05-09 06:40:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-20 10:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (18, 'orange18', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '임나연', '오렌지윙', 'user18@kicktreff.test', '010-2000-0018', 2, TO_DATE('1998-06-15','YYYY-MM-DD'), '04051', '서울 마포구 와우산로', '1801호', '/uploads/profile/user18.png', 1, 1, 44, 0, NULL, TO_DATE('2026-05-07 16:10:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-20 10:05:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (19, 'orange19', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '장우영', '오렌지킥', 'user19@kicktreff.test', '010-2000-0019', 1, TO_DATE('1996-11-05','YYYY-MM-DD'), '04052', '서울 마포구 서교동', '1901호', '/uploads/profile/user19.png', 1, 1, 39, 2500, NULL, TO_DATE('2026-05-08 14:10:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-20 10:10:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (20, 'eagle20', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '김현우', '이글스장', 'user20@kicktreff.test', '010-2000-0020', 1, TO_DATE('1992-01-25','YYYY-MM-DD'), '22242', '인천 미추홀구 문학동', '2001호', '/uploads/profile/user20.png', 1, 1, 68, 9000, NULL, TO_DATE('2026-05-08 12:05:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-20 10:15:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (21, 'eagle21', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '최준혁', '문학포워드', 'user21@kicktreff.test', '010-2000-0021', 1, TO_DATE('1997-04-03','YYYY-MM-DD'), '22243', '인천 미추홀구 주안동', '2101호', '/uploads/profile/user21.png', 1, 1, 82, 10000, NULL, TO_DATE('2026-05-05 22:05:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-20 10:20:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (22, 'eagle22', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '권도영', '도영중원', 'user22@kicktreff.test', '010-2000-0022', 1, TO_DATE('1995-06-18','YYYY-MM-DD'), '22244', '인천 남동구 구월동', '2201호', '/uploads/profile/user22.png', 1, 1, 58, 0, NULL, TO_DATE('2026-05-06 19:30:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-20 10:25:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (23, 'legend23', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '황재민', '수원레전드', 'user23@kicktreff.test', '010-2000-0023', 1, TO_DATE('1989-10-10','YYYY-MM-DD'), '16490', '경기 수원시 팔달구', '2301호', '/uploads/profile/user23.png', 1, 1, 33, 14000, NULL, TO_DATE('2026-05-08 08:15:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-20 10:30:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (24, 'legend24', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '노시현', '시현골리', 'user24@kicktreff.test', '010-2000-0024', 2, TO_DATE('1999-09-09','YYYY-MM-DD'), '16491', '경기 수원시 장안구', '2401호', '/uploads/profile/user24.png', 1, 1, 21, 0, NULL, TO_DATE('2026-05-02 13:15:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-20 10:35:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (25, 'free25', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '정우진', '무소속우진', 'user25@kicktreff.test', '010-2000-0025', 1, TO_DATE('1996-02-28','YYYY-MM-DD'), '06611', '서울 서초구 서초동', '2501호', '/uploads/profile/user25.png', 1, 1, 0, 5000, NULL, TO_DATE('2026-05-09 13:00:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-21 11:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (26, 'free26', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '박하윤', '풋살하윤', 'user26@kicktreff.test', '010-2000-0026', 2, TO_DATE('1998-07-22','YYYY-MM-DD'), '04782', '서울 성동구 성수동', '2601호', '/uploads/profile/user26.png', 1, 1, 11, 0, NULL, TO_DATE('2026-05-08 15:00:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-21 11:05:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (27, 'free27', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '이건우', '건우킥', 'user27@kicktreff.test', '010-2000-0027', 1, TO_DATE('1993-05-13','YYYY-MM-DD'), '07238', '서울 영등포구 여의도동', '2701호', '/uploads/profile/user27.png', 1, 2, 18, 0, TO_DATE('2026-05-20 23:59:59','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-05-01 18:00:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-21 11:10:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO USERS (user_num, login_id, passwd, name, nickname, email, phone, gender, birth_date, zipcode, address_basic, address_detail, profile_image, role, status, tier_score, point_balance, suspended_until, last_login_at, created_at, updated_at) VALUES (28, 'deleted28', '$2a$10$OzAC7cM9sj1Z19Ys33n1sOgEIK3T0bYesGGpF6kb/cQbnr/.sLZoC', '탈퇴회원', '탈퇴회원_0288', 'deleted28@kicktreff.test', '010-0000-0028', 1, TO_DATE('1991-05-13','YYYY-MM-DD'), '00000', '탈퇴 처리됨', '탈퇴 처리됨', NULL, 1, 3, 0, 0, NULL, NULL, TO_DATE('2026-04-21 11:15:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-05-01 09:00:00','YYYY-MM-DD HH24:MI:SS'));

PROMPT - USER_POSITION
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (1, 5, 4, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (2, 5, 3, 2, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (3, 6, 2, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (4, 6, 1, 2, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (5, 7, 3, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (6, 7, 4, 2, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (7, 8, 1, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (8, 9, 4, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (9, 9, 3, 2, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (10, 10, 4, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (11, 11, 3, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (12, 11, 4, 2, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (13, 12, 1, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (14, 13, 3, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (15, 13, 2, 2, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (16, 14, 2, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (17, 15, 3, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (18, 16, 4, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (19, 17, 3, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (20, 17, 4, 2, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (21, 18, 4, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (22, 19, 2, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (23, 20, 3, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (24, 21, 4, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (25, 22, 3, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (26, 23, 2, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (27, 24, 1, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (28, 25, 4, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (29, 26, 3, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (30, 27, 2, 1, SYSDATE);
INSERT INTO USER_POSITION (position_num, user_num, position, is_primary, created_at) VALUES (31, 28, 4, 1, SYSDATE);

PROMPT - CLUBS
INSERT INTO CLUBS (club_num, user_num, name, region, tier_score, descri, max_number, created_at, photo, status, updated_at) VALUES (1, 5, '서울 유나이티드 FC', '서울 강남', 420, '강남권 주말 축구팀입니다. 매너와 패스 플레이를 중요하게 생각합니다.', 20, TO_DATE('2026-04-20','YYYY-MM-DD'), '/uploads/club/seoul_united.png', 1, NULL);
INSERT INTO CLUBS (club_num, user_num, name, region, tier_score, descri, max_number, created_at, photo, status, updated_at) VALUES (2, 9, '강남 번개풋살', '서울 강남', 530, '평일 저녁 풋살 위주로 빠르게 매칭하는 팀입니다.', 15, TO_DATE('2026-04-21','YYYY-MM-DD'), '/uploads/club/gangnam_lightning.png', 1, NULL);
INSERT INTO CLUBS (club_num, user_num, name, region, tier_score, descri, max_number, created_at, photo, status, updated_at) VALUES (3, 13, '성남 블루윙즈', '경기 성남', 310, '성남 지역 20~30대 중심 축구/풋살 혼합 팀입니다.', 18, TO_DATE('2026-04-22','YYYY-MM-DD'), '/uploads/club/seongnam_blue.png', 1, NULL);
INSERT INTO CLUBS (club_num, user_num, name, region, tier_score, descri, max_number, created_at, photo, status, updated_at) VALUES (4, 17, '홍대 오렌지볼', '서울 마포', 160, '즐겁게 뛰고 리뷰를 잘 남기는 친목형 풋살팀입니다.', 12, TO_DATE('2026-04-23','YYYY-MM-DD'), '/uploads/club/orange_ball.png', 1, NULL);
INSERT INTO CLUBS (club_num, user_num, name, region, tier_score, descri, max_number, created_at, photo, status, updated_at) VALUES (5, 20, '인천 이글스', '인천 미추홀', 240, '인천 문학권 축구팀. 토요일 오후 경기를 선호합니다.', 20, TO_DATE('2026-04-24','YYYY-MM-DD'), '/uploads/club/incheon_eagles.png', 1, NULL);
INSERT INTO CLUBS (club_num, user_num, name, region, tier_score, descri, max_number, created_at, photo, status, updated_at) VALUES (6, 23, '수원 레전드', '경기 수원', 90, '신규 팀원 모집 중인 수원 지역 풋살팀입니다.', 10, TO_DATE('2026-04-25','YYYY-MM-DD'), '/uploads/club/suwon_legend.png', 1, NULL);

PROMPT - CLUBS_MEMBER
INSERT INTO CLUBS_MEMBER (clubs_num, user_num, created_at, status, role) VALUES (1, 5, TO_DATE('2026-04-20','YYYY-MM-DD'), 1, 1);
INSERT INTO CLUBS_MEMBER (clubs_num, user_num, created_at, status, role) VALUES (1, 6, TO_DATE('2026-04-20','YYYY-MM-DD'), 1, 2);
INSERT INTO CLUBS_MEMBER (clubs_num, user_num, created_at, status, role) VALUES (1, 7, TO_DATE('2026-04-20','YYYY-MM-DD'), 1, 2);
INSERT INTO CLUBS_MEMBER (clubs_num, user_num, created_at, status, role) VALUES (1, 8, TO_DATE('2026-04-21','YYYY-MM-DD'), 1, 2);
INSERT INTO CLUBS_MEMBER (clubs_num, user_num, created_at, status, role) VALUES (2, 9, TO_DATE('2026-04-21','YYYY-MM-DD'), 1, 1);
INSERT INTO CLUBS_MEMBER (clubs_num, user_num, created_at, status, role) VALUES (2, 10, TO_DATE('2026-04-21','YYYY-MM-DD'), 1, 2);
INSERT INTO CLUBS_MEMBER (clubs_num, user_num, created_at, status, role) VALUES (2, 11, TO_DATE('2026-04-22','YYYY-MM-DD'), 1, 2);
INSERT INTO CLUBS_MEMBER (clubs_num, user_num, created_at, status, role) VALUES (2, 12, TO_DATE('2026-04-22','YYYY-MM-DD'), 1, 2);
INSERT INTO CLUBS_MEMBER (clubs_num, user_num, created_at, status, role) VALUES (3, 13, TO_DATE('2026-04-22','YYYY-MM-DD'), 1, 1);
INSERT INTO CLUBS_MEMBER (clubs_num, user_num, created_at, status, role) VALUES (3, 14, TO_DATE('2026-04-22','YYYY-MM-DD'), 1, 2);
INSERT INTO CLUBS_MEMBER (clubs_num, user_num, created_at, status, role) VALUES (3, 15, TO_DATE('2026-04-23','YYYY-MM-DD'), 1, 2);
INSERT INTO CLUBS_MEMBER (clubs_num, user_num, created_at, status, role) VALUES (3, 16, TO_DATE('2026-04-23','YYYY-MM-DD'), 1, 2);
INSERT INTO CLUBS_MEMBER (clubs_num, user_num, created_at, status, role) VALUES (4, 17, TO_DATE('2026-04-23','YYYY-MM-DD'), 1, 1);
INSERT INTO CLUBS_MEMBER (clubs_num, user_num, created_at, status, role) VALUES (4, 18, TO_DATE('2026-04-23','YYYY-MM-DD'), 1, 2);
INSERT INTO CLUBS_MEMBER (clubs_num, user_num, created_at, status, role) VALUES (4, 19, TO_DATE('2026-04-24','YYYY-MM-DD'), 1, 2);
INSERT INTO CLUBS_MEMBER (clubs_num, user_num, created_at, status, role) VALUES (5, 20, TO_DATE('2026-04-24','YYYY-MM-DD'), 1, 1);
INSERT INTO CLUBS_MEMBER (clubs_num, user_num, created_at, status, role) VALUES (5, 21, TO_DATE('2026-04-24','YYYY-MM-DD'), 1, 2);
INSERT INTO CLUBS_MEMBER (clubs_num, user_num, created_at, status, role) VALUES (5, 22, TO_DATE('2026-04-25','YYYY-MM-DD'), 1, 2);
INSERT INTO CLUBS_MEMBER (clubs_num, user_num, created_at, status, role) VALUES (6, 23, TO_DATE('2026-04-25','YYYY-MM-DD'), 1, 1);
INSERT INTO CLUBS_MEMBER (clubs_num, user_num, created_at, status, role) VALUES (6, 24, TO_DATE('2026-04-25','YYYY-MM-DD'), 1, 2);

PROMPT - CLUB_JOIN_REQUESTS
INSERT INTO CLUB_JOIN_REQUESTS (request_id, user_num, club_num, status, requested_at, processed_at, reject_reason, request_message) VALUES (1, 25, 1, 1, TO_DATE('2026-05-08 13:20:00','YYYY-MM-DD HH24:MI:SS'), NULL, NULL, '주말 축구 꾸준히 참여 가능합니다. FW입니다.');
INSERT INTO CLUB_JOIN_REQUESTS (request_id, user_num, club_num, status, requested_at, processed_at, reject_reason, request_message) VALUES (2, 26, 2, 1, TO_DATE('2026-05-08 15:45:00','YYYY-MM-DD HH24:MI:SS'), NULL, NULL, '풋살 MF로 뛰고 싶습니다. 평일 저녁 가능합니다.');
INSERT INTO CLUB_JOIN_REQUESTS (request_id, user_num, club_num, status, requested_at, processed_at, reject_reason, request_message) VALUES (3, 6, 2, 4, TO_DATE('2026-04-22 12:10:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-22 14:00:00','YYYY-MM-DD HH24:MI:SS'), NULL, '이전 신청 테스트 데이터');
INSERT INTO CLUB_JOIN_REQUESTS (request_id, user_num, club_num, status, requested_at, processed_at, reject_reason, request_message) VALUES (4, 14, 1, 3, TO_DATE('2026-04-24 10:10:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-24 21:00:00','YYYY-MM-DD HH24:MI:SS'), '현재 모집 포지션과 맞지 않습니다.', '수비수로 가입 희망합니다.');
INSERT INTO CLUB_JOIN_REQUESTS (request_id, user_num, club_num, status, requested_at, processed_at, reject_reason, request_message) VALUES (5, 24, 6, 2, TO_DATE('2026-04-25 10:10:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-25 13:00:00','YYYY-MM-DD HH24:MI:SS'), NULL, '수원 지역 골키퍼입니다.');

PROMPT - STADIUMS
INSERT INTO STADIUMS (stadium_num, name, address, photo, status, descri, phone, s_type, open_time, close_time, fee, user_num) VALUES (1, '강남 풋살파크', '서울 강남구 테헤란로 123', '/uploads/stadium/gangnam_futsal.jpg', 1, '주차 가능, 샤워실 보유, 야간 조명 우수', '02-1111-0001', 2, 9, 23, 80000, 2);
INSERT INTO STADIUMS (stadium_num, name, address, photo, status, descri, phone, s_type, open_time, close_time, fee, user_num) VALUES (2, '서울월드컵 보조구장', '서울 마포구 월드컵로 240', '/uploads/stadium/worldcup_sub.jpg', 1, '천연잔디 느낌의 인조잔디, 관중석 일부 운영', '02-1111-0002', 1, 8, 22, 150000, 3);
INSERT INTO STADIUMS (stadium_num, name, address, photo, status, descri, phone, s_type, open_time, close_time, fee, user_num) VALUES (3, '탄천 풋살 아레나', '경기 성남시 분당구 탄천로 215', '/uploads/stadium/tancheon_futsal.jpg', 1, '실내형 풋살장, 우천 시 이용 가능', '031-1111-0003', 2, 10, 24, 70000, 4);
INSERT INTO STADIUMS (stadium_num, name, address, photo, status, descri, phone, s_type, open_time, close_time, fee, user_num) VALUES (4, '난지천 축구장', '서울 마포구 상암동 482', '/uploads/stadium/nanjicheon.jpg', 1, '한강 인근 야외 축구장, 대중교통 접근성 좋음', '02-1111-0004', 1, 9, 21, 120000, 3);
INSERT INTO STADIUMS (stadium_num, name, address, photo, status, descri, phone, s_type, open_time, close_time, fee, user_num) VALUES (5, '수원 빅버드 풋살돔', '경기 수원시 팔달구 월드컵로 310', '/uploads/stadium/suwon_bigbird.jpg', 1, '수원 지역 돔형 풋살장', '031-1111-0005', 2, 8, 23, 90000, 4);
INSERT INTO STADIUMS (stadium_num, name, address, photo, status, descri, phone, s_type, open_time, close_time, fee, user_num) VALUES (6, '인천 문학 풋볼필드', '인천 미추홀구 문학동 482', '/uploads/stadium/incheon_munhak.jpg', 2, '점검 중인 축구장. 기존 예약만 유지됩니다.', '032-1111-0006', 1, 9, 22, 110000, 2);

PROMPT - STADIUM_RESERVATIONS
INSERT INTO STADIUM_RESERVATIONS (res_num, stadium_num, user_num, res_date, res_time, status, ref_num) VALUES (1, 1, 9, TO_DATE('2026-05-01','YYYY-MM-DD'), '20:00-22:00', 1, 2);
INSERT INTO STADIUM_RESERVATIONS (res_num, stadium_num, user_num, res_date, res_time, status, ref_num) VALUES (2, 2, 5, TO_DATE('2026-05-03','YYYY-MM-DD'), '14:00-16:00', 1, 3);
INSERT INTO STADIUM_RESERVATIONS (res_num, stadium_num, user_num, res_date, res_time, status, ref_num) VALUES (3, 3, 13, TO_DATE('2026-05-05','YYYY-MM-DD'), '19:00-21:00', 1, 4);
INSERT INTO STADIUM_RESERVATIONS (res_num, stadium_num, user_num, res_date, res_time, status, ref_num) VALUES (4, 4, 20, TO_DATE('2026-05-08','YYYY-MM-DD'), '16:00-18:00', 1, 3);
INSERT INTO STADIUM_RESERVATIONS (res_num, stadium_num, user_num, res_date, res_time, status, ref_num) VALUES (5, 1, 17, TO_DATE('2026-05-10','YYYY-MM-DD'), '18:00-20:00', 1, 2);
INSERT INTO STADIUM_RESERVATIONS (res_num, stadium_num, user_num, res_date, res_time, status, ref_num) VALUES (6, 2, 5, TO_DATE('2026-05-14','YYYY-MM-DD'), '14:00-16:00', 1, 3);
INSERT INTO STADIUM_RESERVATIONS (res_num, stadium_num, user_num, res_date, res_time, status, ref_num) VALUES (7, 3, 13, TO_DATE('2026-05-15','YYYY-MM-DD'), '20:00-22:00', 1, 4);
INSERT INTO STADIUM_RESERVATIONS (res_num, stadium_num, user_num, res_date, res_time, status, ref_num) VALUES (8, 5, 23, TO_DATE('2026-05-17','YYYY-MM-DD'), '10:00-12:00', 1, 4);
INSERT INTO STADIUM_RESERVATIONS (res_num, stadium_num, user_num, res_date, res_time, status, ref_num) VALUES (9, 6, 20, TO_DATE('2026-05-20','YYYY-MM-DD'), '17:00-19:00', 1, 2);
INSERT INTO STADIUM_RESERVATIONS (res_num, stadium_num, user_num, res_date, res_time, status, ref_num) VALUES (10, 1, 9, TO_DATE('2026-05-24','YYYY-MM-DD'), '20:00-22:00', 1, 2);
INSERT INTO STADIUM_RESERVATIONS (res_num, stadium_num, user_num, res_date, res_time, status, ref_num) VALUES (11, 4, 17, TO_DATE('2026-05-26','YYYY-MM-DD'), '15:00-17:00', 1, 3);
INSERT INTO STADIUM_RESERVATIONS (res_num, stadium_num, user_num, res_date, res_time, status, ref_num) VALUES (12, 2, 5, TO_DATE('2026-05-27','YYYY-MM-DD'), '19:00-21:00', 1, 3);

PROMPT - MATCHES
INSERT INTO MATCHES (match_num, user_num, res_num, status, home_num, away_num, pnum, match_title, tier, ref_num) VALUES (1, 9, 1, 3, 2, 4, 5, '강남 금요 풋살 친선전', 2, 2);
INSERT INTO MATCHES (match_num, user_num, res_num, status, home_num, away_num, pnum, match_title, tier, ref_num) VALUES (2, 5, 2, 3, 1, 5, 11, '상암 주말 축구 매치', 3, 3);
INSERT INTO MATCHES (match_num, user_num, res_num, status, home_num, away_num, pnum, match_title, tier, ref_num) VALUES (3, 13, 3, 3, 3, 2, 5, '탄천 어린이날 풋살전', 2, 4);
INSERT INTO MATCHES (match_num, user_num, res_num, status, home_num, away_num, pnum, match_title, tier, ref_num) VALUES (4, 20, 4, 3, 5, 1, 11, '난지천 리벤지 매치', 3, 3);
INSERT INTO MATCHES (match_num, user_num, res_num, status, home_num, away_num, pnum, match_title, tier, ref_num) VALUES (5, 17, 5, 2, 4, 3, 5, '일요일 저녁 풋살 확정전', 1, 2);
INSERT INTO MATCHES (match_num, user_num, res_num, status, home_num, away_num, pnum, match_title, tier, ref_num) VALUES (6, 5, 6, 2, 1, 2, 11, '상암 정기전 서울 vs 강남', 4, 3);
INSERT INTO MATCHES (match_num, user_num, res_num, status, home_num, away_num, pnum, match_title, tier, ref_num) VALUES (7, 13, 7, 1, 3, NULL, 5, '탄천 금요 풋살 상대 모집', 2, 4);
INSERT INTO MATCHES (match_num, user_num, res_num, status, home_num, away_num, pnum, match_title, tier, ref_num) VALUES (8, 23, 8, 1, 6, NULL, 5, '수원 오전 풋살 모집', 1, 4);
INSERT INTO MATCHES (match_num, user_num, res_num, status, home_num, away_num, pnum, match_title, tier, ref_num) VALUES (9, 20, 9, 4, 5, NULL, 11, '문학 필드 매치 취소건', 2, 2);
INSERT INTO MATCHES (match_num, user_num, res_num, status, home_num, away_num, pnum, match_title, tier, ref_num) VALUES (10, 9, 10, 1, 2, NULL, 5, '강남 야간 풋살 상대 모집', 3, 2);
INSERT INTO MATCHES (match_num, user_num, res_num, status, home_num, away_num, pnum, match_title, tier, ref_num) VALUES (11, 17, 11, 2, 4, 6, 11, '난지천 친선 축구 확정전', 1, 3);
INSERT INTO MATCHES (match_num, user_num, res_num, status, home_num, away_num, pnum, match_title, tier, ref_num) VALUES (12, 5, 12, 1, 1, NULL, 11, '프로젝트 발표 전 최종 매치', 3, 3);

PROMPT - MATCH_APPLICATIONS
INSERT INTO MATCH_APPLICATIONS (apply_num, match_num, club_num, status, applied_at, processed_at) VALUES (1, 1, 4, 2, TO_DATE('2026-04-29 10:00:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-29 11:00:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_APPLICATIONS (apply_num, match_num, club_num, status, applied_at, processed_at) VALUES (2, 2, 5, 2, TO_DATE('2026-04-30 09:30:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-04-30 11:10:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_APPLICATIONS (apply_num, match_num, club_num, status, applied_at, processed_at) VALUES (3, 3, 2, 2, TO_DATE('2026-05-02 13:20:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-05-02 15:00:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_APPLICATIONS (apply_num, match_num, club_num, status, applied_at, processed_at) VALUES (4, 4, 1, 2, TO_DATE('2026-05-06 18:20:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-05-06 21:10:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_APPLICATIONS (apply_num, match_num, club_num, status, applied_at, processed_at) VALUES (5, 5, 3, 2, TO_DATE('2026-05-07 10:00:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-05-07 13:00:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_APPLICATIONS (apply_num, match_num, club_num, status, applied_at, processed_at) VALUES (6, 6, 2, 2, TO_DATE('2026-05-08 09:00:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-05-08 10:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_APPLICATIONS (apply_num, match_num, club_num, status, applied_at, processed_at) VALUES (7, 7, 1, 1, TO_DATE('2026-05-08 17:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO MATCH_APPLICATIONS (apply_num, match_num, club_num, status, applied_at, processed_at) VALUES (8, 7, 5, 1, TO_DATE('2026-05-08 18:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO MATCH_APPLICATIONS (apply_num, match_num, club_num, status, applied_at, processed_at) VALUES (9, 8, 3, 1, TO_DATE('2026-05-08 20:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO MATCH_APPLICATIONS (apply_num, match_num, club_num, status, applied_at, processed_at) VALUES (10, 9, 6, 4, TO_DATE('2026-05-07 12:00:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-05-08 09:00:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_APPLICATIONS (apply_num, match_num, club_num, status, applied_at, processed_at) VALUES (11, 11, 6, 2, TO_DATE('2026-05-08 22:00:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-05-09 08:30:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_APPLICATIONS (apply_num, match_num, club_num, status, applied_at, processed_at) VALUES (12, 12, 3, 1, TO_DATE('2026-05-09 12:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);

PROMPT - MATCH_ATTENDANCE
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (1, 1, 2, 9, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (2, 1, 2, 10, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (3, 1, 2, 11, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (4, 1, 2, 12, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (5, 1, 4, 17, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (6, 1, 4, 18, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (7, 1, 4, 19, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (8, 2, 1, 5, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (9, 2, 1, 6, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (10, 2, 1, 7, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (11, 2, 1, 8, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (12, 2, 5, 20, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (13, 2, 5, 21, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (14, 2, 5, 22, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (15, 3, 3, 13, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (16, 3, 3, 14, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (17, 3, 3, 15, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (18, 3, 3, 16, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (19, 3, 2, 9, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (20, 3, 2, 10, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (21, 3, 2, 11, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (22, 3, 2, 12, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (23, 4, 5, 20, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (24, 4, 5, 21, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (25, 4, 5, 22, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (26, 4, 1, 5, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (27, 4, 1, 6, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (28, 4, 1, 7, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (29, 4, 1, 8, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (30, 5, 4, 17, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (31, 5, 4, 18, 1);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (32, 5, 4, 19, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (33, 5, 3, 13, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (34, 5, 3, 14, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (35, 5, 3, 15, 3);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (36, 5, 3, 16, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (37, 6, 1, 5, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (38, 6, 1, 6, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (39, 6, 1, 7, 1);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (40, 6, 1, 8, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (41, 6, 2, 9, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (42, 6, 2, 10, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (43, 6, 2, 11, 1);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (44, 6, 2, 12, 3);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (45, 11, 4, 17, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (46, 11, 4, 18, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (47, 11, 4, 19, 1);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (48, 11, 6, 23, 2);
INSERT INTO MATCH_ATTENDANCE (roster_num, match_num, club_num, user_num, status) VALUES (49, 11, 6, 24, 2);

PROMPT - MATCH_RESULTS
INSERT INTO MATCH_RESULTS (result_num, match_num, home_score, away_score, win_club, recorded_by, created_at) VALUES (1, 1, 4, 2, 2, 2, TO_DATE('2026-05-01 22:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_RESULTS (result_num, match_num, home_score, away_score, win_club, recorded_by, created_at) VALUES (2, 2, 3, 1, 1, 3, TO_DATE('2026-05-03 16:30:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_RESULTS (result_num, match_num, home_score, away_score, win_club, recorded_by, created_at) VALUES (3, 3, 1, 3, 2, 4, TO_DATE('2026-05-05 21:15:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_RESULTS (result_num, match_num, home_score, away_score, win_club, recorded_by, created_at) VALUES (4, 4, 2, 4, 1, 3, TO_DATE('2026-05-08 18:20:00','YYYY-MM-DD HH24:MI:SS'));

PROMPT - MATCH_PLAYER_RECORDS
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (1, 1, 9, 2, 0, 0, 0, TO_DATE('2026-05-01 22:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (2, 1, 10, 1, 1, 0, 0, TO_DATE('2026-05-01 22:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (3, 1, 11, 1, 1, 1, 0, TO_DATE('2026-05-01 22:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (4, 1, 12, 0, 0, 0, 0, TO_DATE('2026-05-01 22:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (5, 1, 17, 1, 0, 0, 0, TO_DATE('2026-05-01 22:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (6, 1, 18, 1, 0, 0, 0, TO_DATE('2026-05-01 22:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (7, 1, 19, 0, 1, 1, 0, TO_DATE('2026-05-01 22:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (8, 2, 5, 1, 1, 0, 0, TO_DATE('2026-05-03 16:30:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (9, 2, 6, 1, 0, 0, 0, TO_DATE('2026-05-03 16:30:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (10, 2, 7, 1, 1, 0, 0, TO_DATE('2026-05-03 16:30:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (11, 2, 8, 0, 0, 0, 0, TO_DATE('2026-05-03 16:30:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (12, 2, 20, 1, 0, 0, 0, TO_DATE('2026-05-03 16:30:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (13, 2, 21, 0, 1, 1, 0, TO_DATE('2026-05-03 16:30:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (14, 2, 22, 0, 0, 0, 0, TO_DATE('2026-05-03 16:30:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (15, 3, 13, 1, 0, 0, 0, TO_DATE('2026-05-05 21:15:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (16, 3, 14, 0, 0, 0, 0, TO_DATE('2026-05-05 21:15:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (17, 3, 15, 0, 1, 0, 0, TO_DATE('2026-05-05 21:15:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (18, 3, 16, 0, 0, 1, 0, TO_DATE('2026-05-05 21:15:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (19, 3, 9, 1, 1, 0, 0, TO_DATE('2026-05-05 21:15:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (20, 3, 10, 2, 0, 0, 0, TO_DATE('2026-05-05 21:15:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (21, 3, 11, 0, 1, 0, 0, TO_DATE('2026-05-05 21:15:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (22, 3, 12, 0, 0, 0, 0, TO_DATE('2026-05-05 21:15:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (23, 4, 20, 0, 1, 0, 0, TO_DATE('2026-05-08 18:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (24, 4, 21, 1, 0, 0, 0, TO_DATE('2026-05-08 18:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (25, 4, 22, 1, 0, 1, 0, TO_DATE('2026-05-08 18:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (26, 4, 5, 2, 0, 0, 0, TO_DATE('2026-05-08 18:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (27, 4, 6, 0, 1, 0, 0, TO_DATE('2026-05-08 18:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (28, 4, 7, 1, 1, 0, 0, TO_DATE('2026-05-08 18:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_PLAYER_RECORDS (record_num, match_num, user_num, goal, assist, yellow_cards, red_cards, created_at) VALUES (29, 4, 8, 1, 0, 0, 0, TO_DATE('2026-05-08 18:20:00','YYYY-MM-DD HH24:MI:SS'));

PROMPT - MOM_VOTES
INSERT INTO MOM_VOTES (vote_id, match_num, user_num, target_user_num, created_at) VALUES (1, 1, 9, 10, TO_DATE('2026-05-02 09:00:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MOM_VOTES (vote_id, match_num, user_num, target_user_num, created_at) VALUES (2, 1, 10, 9, TO_DATE('2026-05-02 09:10:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MOM_VOTES (vote_id, match_num, user_num, target_user_num, created_at) VALUES (3, 1, 11, 9, TO_DATE('2026-05-02 09:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MOM_VOTES (vote_id, match_num, user_num, target_user_num, created_at) VALUES (4, 1, 17, 9, TO_DATE('2026-05-02 09:30:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MOM_VOTES (vote_id, match_num, user_num, target_user_num, created_at) VALUES (5, 1, 18, 10, TO_DATE('2026-05-02 09:40:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MOM_VOTES (vote_id, match_num, user_num, target_user_num, created_at) VALUES (6, 2, 5, 7, TO_DATE('2026-05-03 20:00:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MOM_VOTES (vote_id, match_num, user_num, target_user_num, created_at) VALUES (7, 2, 6, 5, TO_DATE('2026-05-03 20:10:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MOM_VOTES (vote_id, match_num, user_num, target_user_num, created_at) VALUES (8, 2, 7, 5, TO_DATE('2026-05-03 20:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MOM_VOTES (vote_id, match_num, user_num, target_user_num, created_at) VALUES (9, 2, 20, 5, TO_DATE('2026-05-03 20:30:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MOM_VOTES (vote_id, match_num, user_num, target_user_num, created_at) VALUES (10, 2, 21, 5, TO_DATE('2026-05-03 20:40:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MOM_VOTES (vote_id, match_num, user_num, target_user_num, created_at) VALUES (11, 3, 13, 10, TO_DATE('2026-05-06 08:00:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MOM_VOTES (vote_id, match_num, user_num, target_user_num, created_at) VALUES (12, 3, 14, 10, TO_DATE('2026-05-06 08:10:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MOM_VOTES (vote_id, match_num, user_num, target_user_num, created_at) VALUES (13, 3, 10, 9, TO_DATE('2026-05-06 08:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MOM_VOTES (vote_id, match_num, user_num, target_user_num, created_at) VALUES (14, 3, 11, 10, TO_DATE('2026-05-06 08:30:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MOM_VOTES (vote_id, match_num, user_num, target_user_num, created_at) VALUES (15, 4, 20, 5, TO_DATE('2026-05-08 21:00:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MOM_VOTES (vote_id, match_num, user_num, target_user_num, created_at) VALUES (16, 4, 21, 5, TO_DATE('2026-05-08 21:10:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MOM_VOTES (vote_id, match_num, user_num, target_user_num, created_at) VALUES (17, 4, 5, 7, TO_DATE('2026-05-08 21:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MOM_VOTES (vote_id, match_num, user_num, target_user_num, created_at) VALUES (18, 4, 6, 5, TO_DATE('2026-05-08 21:30:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MOM_VOTES (vote_id, match_num, user_num, target_user_num, created_at) VALUES (19, 4, 7, 5, TO_DATE('2026-05-08 21:40:00','YYYY-MM-DD HH24:MI:SS'));

PROMPT - MANNER_VOTES
INSERT INTO MANNER_VOTES (manner_id, match_num, voter_id, target_user_id, created_at) VALUES (1, 1, 9, 17, TO_DATE('2026-05-02 10:00:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MANNER_VOTES (manner_id, match_num, voter_id, target_user_id, created_at) VALUES (2, 1, 9, 18, TO_DATE('2026-05-02 10:01:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MANNER_VOTES (manner_id, match_num, voter_id, target_user_id, created_at) VALUES (3, 1, 10, 19, TO_DATE('2026-05-02 10:02:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MANNER_VOTES (manner_id, match_num, voter_id, target_user_id, created_at) VALUES (4, 1, 17, 9, TO_DATE('2026-05-02 10:03:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MANNER_VOTES (manner_id, match_num, voter_id, target_user_id, created_at) VALUES (5, 1, 18, 10, TO_DATE('2026-05-02 10:04:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MANNER_VOTES (manner_id, match_num, voter_id, target_user_id, created_at) VALUES (6, 2, 5, 20, TO_DATE('2026-05-03 21:00:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MANNER_VOTES (manner_id, match_num, voter_id, target_user_id, created_at) VALUES (7, 2, 6, 21, TO_DATE('2026-05-03 21:01:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MANNER_VOTES (manner_id, match_num, voter_id, target_user_id, created_at) VALUES (8, 2, 7, 20, TO_DATE('2026-05-03 21:02:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MANNER_VOTES (manner_id, match_num, voter_id, target_user_id, created_at) VALUES (9, 2, 20, 5, TO_DATE('2026-05-03 21:03:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MANNER_VOTES (manner_id, match_num, voter_id, target_user_id, created_at) VALUES (10, 2, 21, 6, TO_DATE('2026-05-03 21:04:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MANNER_VOTES (manner_id, match_num, voter_id, target_user_id, created_at) VALUES (11, 3, 13, 9, TO_DATE('2026-05-06 09:00:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MANNER_VOTES (manner_id, match_num, voter_id, target_user_id, created_at) VALUES (12, 3, 14, 10, TO_DATE('2026-05-06 09:01:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MANNER_VOTES (manner_id, match_num, voter_id, target_user_id, created_at) VALUES (13, 3, 9, 13, TO_DATE('2026-05-06 09:02:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MANNER_VOTES (manner_id, match_num, voter_id, target_user_id, created_at) VALUES (14, 3, 10, 15, TO_DATE('2026-05-06 09:03:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MANNER_VOTES (manner_id, match_num, voter_id, target_user_id, created_at) VALUES (15, 4, 20, 5, TO_DATE('2026-05-08 22:00:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MANNER_VOTES (manner_id, match_num, voter_id, target_user_id, created_at) VALUES (16, 4, 21, 6, TO_DATE('2026-05-08 22:01:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MANNER_VOTES (manner_id, match_num, voter_id, target_user_id, created_at) VALUES (17, 4, 5, 20, TO_DATE('2026-05-08 22:02:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MANNER_VOTES (manner_id, match_num, voter_id, target_user_id, created_at) VALUES (18, 4, 6, 21, TO_DATE('2026-05-08 22:03:00','YYYY-MM-DD HH24:MI:SS'));

PROMPT - MATCH_REVIEWS
INSERT INTO MATCH_REVIEWS (review_num, match_num, user_num, target_club_num, rating, content, created_at) VALUES (1, 1, 9, 4, 5, '상대팀 매너가 좋아서 다음에도 경기하고 싶습니다.', TO_DATE('2026-05-02 11:00:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_REVIEWS (review_num, match_num, user_num, target_club_num, rating, content, created_at) VALUES (2, 1, 17, 2, 4, '속도가 빠른 팀이라 좋은 경험이었습니다.', TO_DATE('2026-05-02 11:10:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_REVIEWS (review_num, match_num, user_num, target_club_num, rating, content, created_at) VALUES (3, 2, 5, 5, 5, '시간 약속이 정확하고 경기 매너도 좋았습니다.', TO_DATE('2026-05-03 22:10:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_REVIEWS (review_num, match_num, user_num, target_club_num, rating, content, created_at) VALUES (4, 2, 20, 1, 5, '패스 플레이가 인상적인 팀이었습니다.', TO_DATE('2026-05-03 22:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_REVIEWS (review_num, match_num, user_num, target_club_num, rating, content, created_at) VALUES (5, 3, 13, 2, 4, '빠른 압박이 강한 팀입니다.', TO_DATE('2026-05-06 10:10:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_REVIEWS (review_num, match_num, user_num, target_club_num, rating, content, created_at) VALUES (6, 3, 9, 3, 4, '성남 팀과 재매치 기대합니다.', TO_DATE('2026-05-06 10:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_REVIEWS (review_num, match_num, user_num, target_club_num, rating, content, created_at) VALUES (7, 4, 20, 1, 5, '결과와 별개로 깔끔한 경기였습니다.', TO_DATE('2026-05-08 22:30:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO MATCH_REVIEWS (review_num, match_num, user_num, target_club_num, rating, content, created_at) VALUES (8, 4, 5, 5, 4, '다음에는 인천 홈에서도 경기하고 싶습니다.', TO_DATE('2026-05-08 22:40:00','YYYY-MM-DD HH24:MI:SS'));

PROMPT - POST
INSERT INTO POST (board_num, user_num, club_num, category, title, content, view_count, created_at, updated_at) VALUES (1, 5, NULL, 1, '서울 지역 주말 매치 구합니다', '서울 강남/마포권 주말 축구 매치 가능한 팀 연락 주세요.', 118, TO_DATE('2026-05-01 09:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO POST (board_num, user_num, club_num, category, title, content, view_count, created_at, updated_at) VALUES (2, 9, NULL, 2, '풋살장 예약 팁 공유', '강남 풋살파크는 평일 저녁 예약 경쟁이 높으니 최소 1주 전 예약 추천합니다.', 94, TO_DATE('2026-05-02 10:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO POST (board_num, user_num, club_num, category, title, content, view_count, created_at, updated_at) VALUES (3, 20, NULL, 3, '상암 경기 후기', '서울 유나이티드와 경기했습니다. 매너 좋고 경기 템포도 좋았습니다.', 152, TO_DATE('2026-05-03 23:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO POST (board_num, user_num, club_num, category, title, content, view_count, created_at, updated_at) VALUES (4, 13, NULL, 1, '성남 블루윙즈 팀원 모집', 'MF/DF 포지션 우대합니다. 주 1회 이상 참여 가능자 환영합니다.', 70, TO_DATE('2026-05-04 11:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO POST (board_num, user_num, club_num, category, title, content, view_count, created_at, updated_at) VALUES (5, 17, NULL, 2, 'MOM 투표 잊지 마세요', '경기 후 48시간 이내 MOM 투표를 해야 집계됩니다.', 55, TO_DATE('2026-05-05 11:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO POST (board_num, user_num, club_num, category, title, content, view_count, created_at, updated_at) VALUES (6, 5, 1, 2, '서울 유나이티드 공지', '5월 14일 상암 정기전 참석 여부를 체크해주세요.', 38, TO_DATE('2026-05-08 09:30:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO POST (board_num, user_num, club_num, category, title, content, view_count, created_at, updated_at) VALUES (7, 7, 1, 3, '상암전 빌드업 전술', '전반에는 4-3-3 형태로 시작하고 후반에는 중원 압박을 강화합시다.', 29, TO_DATE('2026-05-08 10:10:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO POST (board_num, user_num, club_num, category, title, content, view_count, created_at, updated_at) VALUES (8, 9, 2, 2, '강남 번개풋살 공지', '다음 야간 풋살 상대팀 신청이 들어오면 바로 공유하겠습니다.', 42, TO_DATE('2026-05-08 12:10:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO POST (board_num, user_num, club_num, category, title, content, view_count, created_at, updated_at) VALUES (9, 13, 3, 3, '탄천 풋살 수비 전술', '상대 빌드업 차단을 위해 2-2 전환 수비 연습 예정입니다.', 31, TO_DATE('2026-05-08 13:10:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO POST (board_num, user_num, club_num, category, title, content, view_count, created_at, updated_at) VALUES (10, 23, 6, 1, '수원 레전드 자유글', '이번 주 첫 매치 모집 중입니다. 주변 지인 추천도 환영합니다.', 12, TO_DATE('2026-05-09 08:10:00','YYYY-MM-DD HH24:MI:SS'), NULL);

PROMPT - COMMENTS
INSERT INTO COMMENTS (comment_num, board_num, user_num, club_num, content, created_at, updated_at) VALUES (1, 1, 13, NULL, '성남팀도 일정 맞으면 신청하겠습니다.', TO_DATE('2026-05-01 10:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO COMMENTS (comment_num, board_num, user_num, club_num, content, created_at, updated_at) VALUES (2, 1, 20, NULL, '인천팀도 토요일 오후 가능합니다.', TO_DATE('2026-05-01 10:20:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO COMMENTS (comment_num, board_num, user_num, club_num, content, created_at, updated_at) VALUES (3, 2, 17, NULL, '좋은 정보 감사합니다.', TO_DATE('2026-05-02 11:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO COMMENTS (comment_num, board_num, user_num, club_num, content, created_at, updated_at) VALUES (4, 3, 5, NULL, '후기 감사합니다. 다음에도 좋은 경기 부탁드립니다.', TO_DATE('2026-05-03 23:30:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO COMMENTS (comment_num, board_num, user_num, club_num, content, created_at, updated_at) VALUES (5, 4, 25, NULL, '무소속인데 가입 신청했습니다.', TO_DATE('2026-05-04 12:30:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO COMMENTS (comment_num, board_num, user_num, club_num, content, created_at, updated_at) VALUES (6, 6, 6, 1, '참석으로 체크했습니다.', TO_DATE('2026-05-08 10:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO COMMENTS (comment_num, board_num, user_num, club_num, content, created_at, updated_at) VALUES (7, 6, 8, 1, '골키퍼 참석 가능합니다.', TO_DATE('2026-05-08 10:15:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO COMMENTS (comment_num, board_num, user_num, club_num, content, created_at, updated_at) VALUES (8, 7, 5, 1, '좋아요. 경기 전 10분만 더 맞춰봅시다.', TO_DATE('2026-05-08 11:20:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO COMMENTS (comment_num, board_num, user_num, club_num, content, created_at, updated_at) VALUES (9, 8, 10, 2, '5월 24일 매치도 준비하겠습니다.', TO_DATE('2026-05-08 12:40:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO COMMENTS (comment_num, board_num, user_num, club_num, content, created_at, updated_at) VALUES (10, 10, 24, 6, '저도 참석 가능합니다.', TO_DATE('2026-05-09 08:30:00','YYYY-MM-DD HH24:MI:SS'), NULL);

PROMPT - POINT_ITEM
INSERT INTO POINT_ITEM (item_num, item_name, item_description, price_point, status) VALUES (1, '골드 프로필 프레임', '프로필 카드에 골드 테두리를 표시합니다.', 5000, 1);
INSERT INTO POINT_ITEM (item_num, item_name, item_description, price_point, status) VALUES (2, '다이아 배지', '닉네임 옆에 다이아 배지를 표시합니다.', 12000, 1);
INSERT INTO POINT_ITEM (item_num, item_name, item_description, price_point, status) VALUES (3, '스타 플레이어 표시', '팀 상세에서 스타 플레이어 아이콘을 표시합니다.', 8000, 1);
INSERT INTO POINT_ITEM (item_num, item_name, item_description, price_point, status) VALUES (4, '매치 카드 강조권', '개설한 매치 카드를 목록 상단에서 강조합니다.', 3000, 1);
INSERT INTO POINT_ITEM (item_num, item_name, item_description, price_point, status) VALUES (5, '레트로 유니폼 아이콘', '프로필에 레트로 유니폼 아이콘을 표시합니다.', 2000, 1);

PROMPT - POINT_TRANSACTION
INSERT INTO POINT_TRANSACTION (transaction_num, user_num, point_amount, transaction_type, description, created_at) VALUES (1, 5, 50000, 1, '포인트 충전 시뮬레이션', TO_DATE('2026-05-01 09:00:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO POINT_TRANSACTION (transaction_num, user_num, point_amount, transaction_type, description, created_at) VALUES (2, 5, 12000, 2, '다이아 배지 구매', TO_DATE('2026-05-01 09:10:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO POINT_TRANSACTION (transaction_num, user_num, point_amount, transaction_type, description, created_at) VALUES (3, 5, 8000, 2, '스타 플레이어 표시 구매', TO_DATE('2026-05-01 09:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO POINT_TRANSACTION (transaction_num, user_num, point_amount, transaction_type, description, created_at) VALUES (4, 9, 50000, 1, '포인트 충전 시뮬레이션', TO_DATE('2026-05-02 09:00:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO POINT_TRANSACTION (transaction_num, user_num, point_amount, transaction_type, description, created_at) VALUES (5, 9, 3000, 2, '매치 카드 강조권 구매', TO_DATE('2026-05-02 09:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO POINT_TRANSACTION (transaction_num, user_num, point_amount, transaction_type, description, created_at) VALUES (6, 13, 30000, 1, '포인트 충전 시뮬레이션', TO_DATE('2026-05-03 10:00:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO POINT_TRANSACTION (transaction_num, user_num, point_amount, transaction_type, description, created_at) VALUES (7, 13, 5000, 2, '골드 프로필 프레임 구매', TO_DATE('2026-05-03 10:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO POINT_TRANSACTION (transaction_num, user_num, point_amount, transaction_type, description, created_at) VALUES (8, 20, 10000, 1, '포인트 충전 시뮬레이션', TO_DATE('2026-05-04 12:00:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO POINT_TRANSACTION (transaction_num, user_num, point_amount, transaction_type, description, created_at) VALUES (9, 20, 2000, 2, '레트로 유니폼 아이콘 구매', TO_DATE('2026-05-04 12:10:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO POINT_TRANSACTION (transaction_num, user_num, point_amount, transaction_type, description, created_at) VALUES (10, 23, 15000, 1, '포인트 충전 시뮬레이션', TO_DATE('2026-05-05 14:00:00','YYYY-MM-DD HH24:MI:SS'));

PROMPT - MEMBER_ITEM
INSERT INTO MEMBER_ITEM (member_item_num, item_num, user_num, created_at, status) VALUES (1, 2, 5, TO_DATE('2026-05-01 09:10:00','YYYY-MM-DD HH24:MI:SS'), 1);
INSERT INTO MEMBER_ITEM (member_item_num, item_num, user_num, created_at, status) VALUES (2, 3, 5, TO_DATE('2026-05-01 09:20:00','YYYY-MM-DD HH24:MI:SS'), 1);
INSERT INTO MEMBER_ITEM (member_item_num, item_num, user_num, created_at, status) VALUES (3, 4, 9, TO_DATE('2026-05-02 09:20:00','YYYY-MM-DD HH24:MI:SS'), 1);
INSERT INTO MEMBER_ITEM (member_item_num, item_num, user_num, created_at, status) VALUES (4, 1, 13, TO_DATE('2026-05-03 10:20:00','YYYY-MM-DD HH24:MI:SS'), 1);
INSERT INTO MEMBER_ITEM (member_item_num, item_num, user_num, created_at, status) VALUES (5, 5, 20, TO_DATE('2026-05-04 12:10:00','YYYY-MM-DD HH24:MI:SS'), 1);

PROMPT - NOTICE
INSERT INTO NOTICE (notice_num, title, content, created_at, updated_at) VALUES (1, 'KICK-TREFF 베타 오픈 안내', '아마추어 축구 매칭 및 팀 관리 플랫폼 베타 서비스를 시작합니다.', TO_DATE('2026-04-27 09:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO NOTICE (notice_num, title, content, created_at, updated_at) VALUES (2, '경기 결과 등록 안내', '심판 계정은 경기 종료 후 48시간 이내 결과를 등록해주세요.', TO_DATE('2026-05-01 09:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO NOTICE (notice_num, title, content, created_at, updated_at) VALUES (3, '포인트 충전 시뮬레이션 안내', '현재 포인트 충전은 실제 결제가 발생하지 않는 시연 기능입니다.', TO_DATE('2026-05-02 09:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO NOTICE (notice_num, title, content, created_at, updated_at) VALUES (4, '비매너 신고 처리 기준', '욕설, 노쇼, 고의적인 경기 방해는 관리자 검토 후 제재될 수 있습니다.', TO_DATE('2026-05-04 09:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO NOTICE (notice_num, title, content, created_at, updated_at) VALUES (5, '5월 업데이트 예정', '팀 랭킹과 개인 랭킹 화면이 개선될 예정입니다.', TO_DATE('2026-05-08 09:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);

PROMPT - INQUIRY
INSERT INTO INQUIRY (inquiry_num, user_num, title, content, answer, status, created_at, answer_at) VALUES (1, 5, '팀 로고가 보이지 않습니다', '팀 상세 화면에서 로고 이미지가 깨져 보입니다.', '이미지 경로를 확인했습니다. 다시 업로드 부탁드립니다.', 2, TO_DATE('2026-05-01 12:00:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-05-01 18:00:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO INQUIRY (inquiry_num, user_num, title, content, answer, status, created_at, answer_at) VALUES (2, 9, '매치 신청 알림 문의', '매치 신청을 받았는데 알림이 늦게 왔습니다.', NULL, 1, TO_DATE('2026-05-08 15:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO INQUIRY (inquiry_num, user_num, title, content, answer, status, created_at, answer_at) VALUES (3, 13, '심판 배정 기준 문의', '구장별 심판 배정 기준이 궁금합니다.', '등록 구장에 지정된 심판이 자동으로 표시됩니다.', 2, TO_DATE('2026-05-04 10:00:00','YYYY-MM-DD HH24:MI:SS'), TO_DATE('2026-05-04 16:10:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO INQUIRY (inquiry_num, user_num, title, content, answer, status, created_at, answer_at) VALUES (4, 20, '포인트 환불 문의', '시뮬레이션 포인트도 환불 처리가 되나요?', NULL, 1, TO_DATE('2026-05-07 11:00:00','YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO INQUIRY (inquiry_num, user_num, title, content, answer, status, created_at, answer_at) VALUES (5, 25, '가입 신청 상태 문의', '팀 가입 신청 후 어디에서 상태를 볼 수 있나요?', NULL, 1, TO_DATE('2026-05-08 16:30:00','YYYY-MM-DD HH24:MI:SS'), NULL);

PROMPT - REPORT
INSERT INTO REPORT (report_num, user_num, target_id, report_type, reason, status, created_at, response, processed_at) VALUES (1, 5, 27, '3', '매치 채팅에서 욕설을 했습니다.', 1, TO_DATE('2026-05-01 19:00:00','YYYY-MM-DD HH24:MI:SS'), NULL, NULL);
INSERT INTO REPORT (report_num, user_num, target_id, report_type, reason, status, created_at, response, processed_at) VALUES (2, 9, 28, '3', '탈퇴 전 노쇼 이력이 있습니다.', 2, TO_DATE('2026-05-02 19:00:00','YYYY-MM-DD HH24:MI:SS'), '탈퇴회원으로 기록만 보존합니다.', TO_DATE('2026-05-03 09:00:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO REPORT (report_num, user_num, target_id, report_type, reason, status, created_at, response, processed_at) VALUES (3, 13, 27, '3', '매너 불량 신고입니다.', 2, TO_DATE('2026-05-03 19:00:00','YYYY-MM-DD HH24:MI:SS'), '7일 제재 처리했습니다.', TO_DATE('2026-05-04 09:00:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO REPORT (report_num, user_num, target_id, report_type, reason, status, created_at, response, processed_at) VALUES (4, 20, 26, '3', '허위 정보로 의심됩니다.', 3, TO_DATE('2026-05-04 19:00:00','YYYY-MM-DD HH24:MI:SS'), '증거 부족으로 반려되었습니다.', TO_DATE('2026-05-05 09:00:00','YYYY-MM-DD HH24:MI:SS'));

PROMPT - NOTIFICATION
INSERT INTO NOTIFICATION (notification_num, user_num, title, content, notification_type, is_read, created_at) VALUES (1, 25, '팀 가입 신청 완료', '서울 유나이티드 FC 가입 신청이 접수되었습니다.', 1, 1, TO_DATE('2026-05-08 13:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO NOTIFICATION (notification_num, user_num, title, content, notification_type, is_read, created_at) VALUES (2, 5, '새 가입 신청 도착', '무소속우진님이 팀 가입을 신청했습니다.', 1, 1, TO_DATE('2026-05-08 13:21:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO NOTIFICATION (notification_num, user_num, title, content, notification_type, is_read, created_at) VALUES (3, 26, '팀 가입 신청 완료', '강남 번개풋살 가입 신청이 접수되었습니다.', 1, 1, TO_DATE('2026-05-08 15:45:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO NOTIFICATION (notification_num, user_num, title, content, notification_type, is_read, created_at) VALUES (4, 9, '새 가입 신청 도착', '풋살하윤님이 팀 가입을 신청했습니다.', 1, 1, TO_DATE('2026-05-08 15:46:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO NOTIFICATION (notification_num, user_num, title, content, notification_type, is_read, created_at) VALUES (5, 17, '매치 확정', '일요일 저녁 풋살 확정전이 확정되었습니다.', 2, 2, TO_DATE('2026-05-07 13:01:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO NOTIFICATION (notification_num, user_num, title, content, notification_type, is_read, created_at) VALUES (6, 13, '매치 확정', '홍대 오렌지볼과의 매치가 확정되었습니다.', 2, 1, TO_DATE('2026-05-07 13:01:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO NOTIFICATION (notification_num, user_num, title, content, notification_type, is_read, created_at) VALUES (7, 2, '새 매치 배정', '강남 풋살파크 경기 기록 대상이 추가되었습니다.', 3, 1, TO_DATE('2026-05-07 13:02:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO NOTIFICATION (notification_num, user_num, title, content, notification_type, is_read, created_at) VALUES (8, 5, '경기 결과 등록됨', '난지천 리벤지 매치 결과가 등록되었습니다.', 2, 2, TO_DATE('2026-05-08 18:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO NOTIFICATION (notification_num, user_num, title, content, notification_type, is_read, created_at) VALUES (9, 20, '경기 결과 등록됨', '난지천 리벤지 매치 결과가 등록되었습니다.', 2, 1, TO_DATE('2026-05-08 18:20:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO NOTIFICATION (notification_num, user_num, title, content, notification_type, is_read, created_at) VALUES (10, 27, '회원 제재 안내', '신고 처리 결과 계정이 일시 정지되었습니다.', 4, 1, TO_DATE('2026-05-04 09:00:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO NOTIFICATION (notification_num, user_num, title, content, notification_type, is_read, created_at) VALUES (11, 9, '매치 신청 도착', '프로젝트 발표 전 최종 매치에 성남 블루윙즈가 신청했습니다.', 2, 1, TO_DATE('2026-05-09 12:00:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO NOTIFICATION (notification_num, user_num, title, content, notification_type, is_read, created_at) VALUES (12, 1, '미답변 문의 발생', '신규 1:1 문의가 접수되었습니다.', 5, 1, TO_DATE('2026-05-08 16:30:00','YYYY-MM-DD HH24:MI:SS'));

PROMPT - ZBOARD_CHATROOM
INSERT INTO ZBOARD_CHATROOM (chatroom_num, board_num, writer_num, reader_num, room_date) VALUES (1, 1, 5, 13, TO_DATE('2026-05-01 10:05:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO ZBOARD_CHATROOM (chatroom_num, board_num, writer_num, reader_num, room_date) VALUES (2, 1, 5, 20, TO_DATE('2026-05-01 10:25:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO ZBOARD_CHATROOM (chatroom_num, board_num, writer_num, reader_num, room_date) VALUES (3, 4, 13, 25, TO_DATE('2026-05-04 12:35:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO ZBOARD_CHATROOM (chatroom_num, board_num, writer_num, reader_num, room_date) VALUES (4, 2, 9, 17, TO_DATE('2026-05-02 11:05:00','YYYY-MM-DD HH24:MI:SS'));
INSERT INTO ZBOARD_CHATROOM (chatroom_num, board_num, writer_num, reader_num, room_date) VALUES (5, 10, 23, 24, TO_DATE('2026-05-09 08:35:00','YYYY-MM-DD HH24:MI:SS'));

PROMPT - ZBOARD_CHAT
INSERT INTO ZBOARD_CHAT (chat_num, chatroom_num, user_num, message, chat_date, read_check) VALUES (1, 1, 13, '안녕하세요. 성남 블루윙즈입니다. 매치 가능 일정 문의드립니다.', TO_DATE('2026-05-01 10:06:00','YYYY-MM-DD HH24:MI:SS'), 0);
INSERT INTO ZBOARD_CHAT (chat_num, chatroom_num, user_num, message, chat_date, read_check) VALUES (2, 1, 5, '안녕하세요. 5월 14일 상암 일정 가능합니다.', TO_DATE('2026-05-01 10:10:00','YYYY-MM-DD HH24:MI:SS'), 0);
INSERT INTO ZBOARD_CHAT (chat_num, chatroom_num, user_num, message, chat_date, read_check) VALUES (3, 1, 13, '좋습니다. 팀원 확인 후 신청하겠습니다.', TO_DATE('2026-05-01 10:15:00','YYYY-MM-DD HH24:MI:SS'), 1);
INSERT INTO ZBOARD_CHAT (chat_num, chatroom_num, user_num, message, chat_date, read_check) VALUES (4, 2, 20, '인천 이글스도 토요일 오후 가능하니 매치 잡아주세요.', TO_DATE('2026-05-01 10:26:00','YYYY-MM-DD HH24:MI:SS'), 0);
INSERT INTO ZBOARD_CHAT (chat_num, chatroom_num, user_num, message, chat_date, read_check) VALUES (5, 2, 5, '이번 주는 확정됐고 다음 주에 연락드리겠습니다.', TO_DATE('2026-05-01 10:30:00','YYYY-MM-DD HH24:MI:SS'), 0);
INSERT INTO ZBOARD_CHAT (chat_num, chatroom_num, user_num, message, chat_date, read_check) VALUES (6, 3, 25, '안녕하세요. 가입 신청했습니다. 확인 부탁드립니다.', TO_DATE('2026-05-04 12:36:00','YYYY-MM-DD HH24:MI:SS'), 0);
INSERT INTO ZBOARD_CHAT (chat_num, chatroom_num, user_num, message, chat_date, read_check) VALUES (7, 3, 13, '안녕하세요. 포지션과 가능 요일 확인 부탁드립니다.', TO_DATE('2026-05-04 12:40:00','YYYY-MM-DD HH24:MI:SS'), 1);
INSERT INTO ZBOARD_CHAT (chat_num, chatroom_num, user_num, message, chat_date, read_check) VALUES (8, 4, 17, '강남 풋살파크 예약 팁 감사합니다.', TO_DATE('2026-05-02 11:06:00','YYYY-MM-DD HH24:MI:SS'), 0);
INSERT INTO ZBOARD_CHAT (chat_num, chatroom_num, user_num, message, chat_date, read_check) VALUES (9, 4, 9, '예약 필요하면 다음에 같이 잡아드릴게요.', TO_DATE('2026-05-02 11:15:00','YYYY-MM-DD HH24:MI:SS'), 0);
INSERT INTO ZBOARD_CHAT (chat_num, chatroom_num, user_num, message, chat_date, read_check) VALUES (10, 5, 24, '이번 주 일요일 오전 참석 가능합니다.', TO_DATE('2026-05-09 08:36:00','YYYY-MM-DD HH24:MI:SS'), 0);
INSERT INTO ZBOARD_CHAT (chat_num, chatroom_num, user_num, message, chat_date, read_check) VALUES (11, 5, 23, '좋아요. 출발 전에 한번 더 공지하겠습니다.', TO_DATE('2026-05-09 08:40:00','YYYY-MM-DD HH24:MI:SS'), 1);

COMMIT;

PROMPT 2. RESET SEQUENCES TO NEXT VALUES
DECLARE
  PROCEDURE reset_seq(p_name VARCHAR2, p_start NUMBER) IS
  BEGIN
    BEGIN
      EXECUTE IMMEDIATE 'DROP SEQUENCE ' || p_name;
    EXCEPTION
      WHEN OTHERS THEN
        IF SQLCODE <> -2289 THEN
          RAISE;
        END IF;
    END;
    EXECUTE IMMEDIATE 'CREATE SEQUENCE ' || p_name || ' START WITH ' || p_start || ' INCREMENT BY 1 NOCACHE NOCYCLE';
    DBMS_OUTPUT.PUT_LINE('RESET ' || p_name || ' START WITH ' || p_start);
  END;
BEGIN
  reset_seq('USERS_SEQ', 29);
  reset_seq('USER_POSITION_SEQ', 32);
  reset_seq('CLUBS_SEQ', 7);
  reset_seq('CLUB_JOIN_REQUESTS_SEQ', 6);
  reset_seq('STADIUMS_SEQ', 7);
  reset_seq('STADIUM_RESERVATIONS_SEQ', 13);
  reset_seq('MATCHES_SEQ', 13);
  reset_seq('MATCH_APPLICATIONS_SEQ', 13);
  reset_seq('MATCH_ATTENDANCE_SEQ', 50);
  reset_seq('MATCH_RESULTS_SEQ', 5);
  reset_seq('MATCH_PLAYER_RECORDS_SEQ', 30);
  reset_seq('MOM_VOTES_SEQ', 20);
  reset_seq('MANNER_VOTES_SEQ', 19);
  reset_seq('MATCH_REVIEWS_SEQ', 9);
  reset_seq('POST_SEQ', 11);
  reset_seq('COMMENTS_SEQ', 11);
  reset_seq('POINT_ITEM_SEQ', 6);
  reset_seq('POINT_TRANSACTION_SEQ', 11);
  reset_seq('MEMBER_ITEM_SEQ', 6);
  reset_seq('NOTICE_SEQ', 6);
  reset_seq('INQUIRY_SEQ', 6);
  reset_seq('REPORT_SEQ', 5);
  reset_seq('NOTIFICATION_SEQ', 13);
  reset_seq('ZBOARD_CHATROOM_SEQ', 6);
  reset_seq('ZBOARD_CHAT_SEQ', 12);
END;
/

PROMPT 3. CHECK COUNTS
SELECT 'USERS' AS table_name, COUNT(*) AS cnt FROM USERS;
SELECT 'USER_POSITION' AS table_name, COUNT(*) AS cnt FROM USER_POSITION;
SELECT 'CLUBS' AS table_name, COUNT(*) AS cnt FROM CLUBS;
SELECT 'CLUBS_MEMBER' AS table_name, COUNT(*) AS cnt FROM CLUBS_MEMBER;
SELECT 'CLUB_JOIN_REQUESTS' AS table_name, COUNT(*) AS cnt FROM CLUB_JOIN_REQUESTS;
SELECT 'STADIUMS' AS table_name, COUNT(*) AS cnt FROM STADIUMS;
SELECT 'STADIUM_RESERVATIONS' AS table_name, COUNT(*) AS cnt FROM STADIUM_RESERVATIONS;
SELECT 'MATCHES' AS table_name, COUNT(*) AS cnt FROM MATCHES;
SELECT 'MATCH_APPLICATIONS' AS table_name, COUNT(*) AS cnt FROM MATCH_APPLICATIONS;
SELECT 'MATCH_ATTENDANCE' AS table_name, COUNT(*) AS cnt FROM MATCH_ATTENDANCE;
SELECT 'MATCH_RESULTS' AS table_name, COUNT(*) AS cnt FROM MATCH_RESULTS;
SELECT 'MATCH_PLAYER_RECORDS' AS table_name, COUNT(*) AS cnt FROM MATCH_PLAYER_RECORDS;
SELECT 'MOM_VOTES' AS table_name, COUNT(*) AS cnt FROM MOM_VOTES;
SELECT 'MANNER_VOTES' AS table_name, COUNT(*) AS cnt FROM MANNER_VOTES;
SELECT 'MATCH_REVIEWS' AS table_name, COUNT(*) AS cnt FROM MATCH_REVIEWS;
SELECT 'POST' AS table_name, COUNT(*) AS cnt FROM POST;
SELECT 'COMMENTS' AS table_name, COUNT(*) AS cnt FROM COMMENTS;
SELECT 'POINT_ITEM' AS table_name, COUNT(*) AS cnt FROM POINT_ITEM;
SELECT 'POINT_TRANSACTION' AS table_name, COUNT(*) AS cnt FROM POINT_TRANSACTION;
SELECT 'MEMBER_ITEM' AS table_name, COUNT(*) AS cnt FROM MEMBER_ITEM;
SELECT 'NOTICE' AS table_name, COUNT(*) AS cnt FROM NOTICE;
SELECT 'INQUIRY' AS table_name, COUNT(*) AS cnt FROM INQUIRY;
SELECT 'REPORT' AS table_name, COUNT(*) AS cnt FROM REPORT;
SELECT 'NOTIFICATION' AS table_name, COUNT(*) AS cnt FROM NOTIFICATION;
SELECT 'ZBOARD_CHATROOM' AS table_name, COUNT(*) AS cnt FROM ZBOARD_CHATROOM;
SELECT 'ZBOARD_CHAT' AS table_name, COUNT(*) AS cnt FROM ZBOARD_CHAT;

PROMPT 완료: KICK-TREFF 더미데이터 삽입 및 시퀀스 재설정이 끝났습니다.