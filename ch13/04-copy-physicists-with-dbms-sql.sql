SET SERVEROUTPUT ON
SET PAGESIZE 50
SET LINESIZE 100
COLUMN names FORMAT A25
COLUMN birth_date FORMAT A10

DELETE FROM ch13_physicist_new;

DECLARE
    v_select_cursor INTEGER;
    v_insert_cursor INTEGER;
    v_result INTEGER;
    v_ids ch13_physicist.ids%TYPE;
    v_names ch13_physicist.names%TYPE;
    v_birth_dt ch13_physicist.birth_dt%TYPE;
    v_count NUMBER := 0;
BEGIN
    v_select_cursor := DBMS_SQL.OPEN_CURSOR;
    DBMS_SQL.PARSE(v_select_cursor,
        'SELECT ids, names, birth_dt FROM ch13_physicist ORDER BY ids',
        DBMS_SQL.NATIVE);

    DBMS_SQL.DEFINE_COLUMN(v_select_cursor, 1, v_ids);
    DBMS_SQL.DEFINE_COLUMN(v_select_cursor, 2, v_names, 50);
    DBMS_SQL.DEFINE_COLUMN(v_select_cursor, 3, v_birth_dt);
    v_result := DBMS_SQL.EXECUTE(v_select_cursor);

    v_insert_cursor := DBMS_SQL.OPEN_CURSOR;
    DBMS_SQL.PARSE(v_insert_cursor,
        'INSERT INTO ch13_physicist_new (ids, names, birth_dt) VALUES (:ids, :names, :birth_dt)',
        DBMS_SQL.NATIVE);

    WHILE DBMS_SQL.FETCH_ROWS(v_select_cursor) > 0 LOOP
        DBMS_SQL.COLUMN_VALUE(v_select_cursor, 1, v_ids);
        DBMS_SQL.COLUMN_VALUE(v_select_cursor, 2, v_names);
        DBMS_SQL.COLUMN_VALUE(v_select_cursor, 3, v_birth_dt);

        DBMS_SQL.BIND_VARIABLE(v_insert_cursor, ':ids', v_ids);
        DBMS_SQL.BIND_VARIABLE(v_insert_cursor, ':names', v_names);
        DBMS_SQL.BIND_VARIABLE(v_insert_cursor, ':birth_dt', v_birth_dt);
        v_result := DBMS_SQL.EXECUTE(v_insert_cursor);
        v_count := v_count + v_result;
    END LOOP;

    DBMS_SQL.CLOSE_CURSOR(v_select_cursor);
    DBMS_SQL.CLOSE_CURSOR(v_insert_cursor);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('DBMS_SQL로 복사된 행 수: ' || v_count);
EXCEPTION
    WHEN OTHERS THEN
        IF v_select_cursor IS NOT NULL THEN
            IF DBMS_SQL.IS_OPEN(v_select_cursor) THEN
                DBMS_SQL.CLOSE_CURSOR(v_select_cursor);
            END IF;
        END IF;
        IF v_insert_cursor IS NOT NULL THEN
            IF DBMS_SQL.IS_OPEN(v_insert_cursor) THEN
                DBMS_SQL.CLOSE_CURSOR(v_insert_cursor);
            END IF;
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
