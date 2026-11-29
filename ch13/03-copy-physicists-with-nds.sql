SET SERVEROUTPUT ON
SET PAGESIZE 50
SET LINESIZE 100
COLUMN names FORMAT A25
COLUMN birth_date FORMAT A10

DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM user_tables
    WHERE table_name = 'CH13_PHYSICIST';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE
            'CREATE TABLE ch13_physicist (ids NUMBER, names VARCHAR2(50), birth_dt DATE)';

        EXECUTE IMMEDIATE q'[
            INSERT ALL
                INTO ch13_physicist VALUES (1, 'Galileo Galilei', DATE '1564-02-15')
                INTO ch13_physicist VALUES (2, 'Isaac Newton', DATE '1643-01-04')
                INTO ch13_physicist VALUES (3, 'Max Plank', DATE '1858-04-23')
                INTO ch13_physicist VALUES (4, 'Albert Einstein', DATE '1879-03-14')
            SELECT 1 FROM dual
        ]';
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('원본 테이블과 실습 데이터 생성 완료');
    END IF;
END;
/

EXEC ch13_exam_crt_table_proc('CH13_PHYSICIST');

DELETE FROM ch13_physicist_new;

SELECT COUNT(*) AS before_count
FROM ch13_physicist_new;

DECLARE
    v_cursor SYS_REFCURSOR;
    v_physicist ch13_physicist%ROWTYPE;
    v_count NUMBER := 0;
BEGIN
    OPEN v_cursor FOR
        'SELECT ids, names, birth_dt FROM ch13_physicist ORDER BY ids';

    LOOP
        FETCH v_cursor INTO v_physicist;
        EXIT WHEN v_cursor%NOTFOUND;

        EXECUTE IMMEDIATE
            'INSERT INTO ch13_physicist_new (ids, names, birth_dt) VALUES (:1, :2, :3)'
            USING v_physicist.ids, v_physicist.names, v_physicist.birth_dt;

        v_count := v_count + 1;
    END LOOP;

    CLOSE v_cursor;
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('복사된 행 수: ' || v_count);
EXCEPTION
    WHEN OTHERS THEN
        IF v_cursor%ISOPEN THEN
            CLOSE v_cursor;
        END IF;
        ROLLBACK;
        RAISE;
END;
/

SELECT ids, names, TO_CHAR(birth_dt, 'YYYY-MM-DD') AS birth_date
FROM ch13_physicist_new
ORDER BY ids;

SELECT (SELECT COUNT(*) FROM ch13_physicist) AS source_count,
       (SELECT COUNT(*) FROM ch13_physicist_new) AS copy_count
FROM dual;
