/* 고객센터 기능 보강용 컬럼 추가 */

DECLARE
    v_cnt NUMBER;
BEGIN
    /* INQUIRY: 문의 유형 */
    SELECT COUNT(*)
      INTO v_cnt
      FROM USER_TAB_COLS
     WHERE TABLE_NAME = 'INQUIRY'
       AND COLUMN_NAME = 'INQUIRY_TYPE';

    IF v_cnt = 0 THEN
        EXECUTE IMMEDIATE 'ALTER TABLE inquiry ADD inquiry_type NUMBER(1) DEFAULT 4 NOT NULL';
    END IF;

    /* INQUIRY: 첨부 이미지 3장 */
    SELECT COUNT(*)
      INTO v_cnt
      FROM USER_TAB_COLS
     WHERE TABLE_NAME = 'INQUIRY'
       AND COLUMN_NAME = 'IMAGE1';

    IF v_cnt = 0 THEN
        EXECUTE IMMEDIATE 'ALTER TABLE inquiry ADD image1 VARCHAR2(400)';
    END IF;

    SELECT COUNT(*)
      INTO v_cnt
      FROM USER_TAB_COLS
     WHERE TABLE_NAME = 'INQUIRY'
       AND COLUMN_NAME = 'IMAGE2';

    IF v_cnt = 0 THEN
        EXECUTE IMMEDIATE 'ALTER TABLE inquiry ADD image2 VARCHAR2(400)';
    END IF;

    SELECT COUNT(*)
      INTO v_cnt
      FROM USER_TAB_COLS
     WHERE TABLE_NAME = 'INQUIRY'
       AND COLUMN_NAME = 'IMAGE3';

    IF v_cnt = 0 THEN
        EXECUTE IMMEDIATE 'ALTER TABLE inquiry ADD image3 VARCHAR2(400)';
    END IF;

    /* NOTICE: 조회수 */
    SELECT COUNT(*)
      INTO v_cnt
      FROM USER_TAB_COLS
     WHERE TABLE_NAME = 'NOTICE'
       AND COLUMN_NAME = 'VIEW_COUNT';

    IF v_cnt = 0 THEN
        EXECUTE IMMEDIATE 'ALTER TABLE notice ADD view_count NUMBER DEFAULT 0 NOT NULL';
    END IF;

    /* NOTICE: 상태값 */
    SELECT COUNT(*)
      INTO v_cnt
      FROM USER_TAB_COLS
     WHERE TABLE_NAME = 'NOTICE'
       AND COLUMN_NAME = 'STATUS';

    IF v_cnt = 0 THEN
        EXECUTE IMMEDIATE 'ALTER TABLE notice ADD status NUMBER(1) DEFAULT 1 NOT NULL';
    END IF;

    /* REPORT: 게시글/댓글 신고의 실제 대상 번호 */
    SELECT COUNT(*)
      INTO v_cnt
      FROM USER_TAB_COLS
     WHERE TABLE_NAME = 'REPORT'
       AND COLUMN_NAME = 'TARGET_REF_ID';

    IF v_cnt = 0 THEN
        EXECUTE IMMEDIATE 'ALTER TABLE report ADD target_ref_id NUMBER';
    END IF;
END;
/