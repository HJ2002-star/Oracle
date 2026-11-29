SET SERVEROUTPUT ON
SET PAGESIZE 50
SET LINESIZE 100
COLUMN names FORMAT A25
COLUMN birth_date FORMAT A10

DELETE FROM ch13_physicist_new;

DECLARE
    v_ids DBMS_SQL.NUMBER_TABLE;
    v_names DBMS_SQL.VARCHAR2_TABLE;
    v_birth_dates DBMS_SQL.DATE_TABLE;
    v_cursor INTEGER;
    v_count INTEGER := 0;
BEGIN
    SELECT ids, names, birth_dt
    BULK COLLECT INTO v_ids, v_names, v_birth_dates
    FROM ch13_physicist
    ORDER BY ids;

    IF v_ids.COUNT > 0 THEN
        v_cursor := DBMS_SQL.OPEN_CURSOR;
        DBMS_SQL.PARSE(v_cursor,
            'INSERT INTO ch13_physicist_new (ids, names, birth_dt) VALUES (:ids, :names, :birth_dt)',
            DBMS_SQL.NATIVE);

        DBMS_SQL.BIND_ARRAY(v_cursor, ':ids', v_ids);
        DBMS_SQL.BIND_ARRAY(v_cursor, ':names', v_names);
        DBMS_SQL.BIND_ARRAY(v_cursor, ':birth_dt', v_birth_dates);
        v_count := DBMS_SQL.EXECUTE(v_cursor);
        DBMS_SQL.CLOSE_CURSOR(v_cursor);
    END IF;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('BULK DML로 복사된 행 수: ' || v_count);
EXCEPTION
    WHEN OTHERS THEN
        IF v_cursor IS NOT NULL THEN
            IF DBMS_SQL.IS_OPEN(v_cursor) THEN
                DBMS_SQL.CLOSE_CURSOR(v_cursor);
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
