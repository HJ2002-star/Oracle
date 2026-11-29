SET SERVEROUTPUT ON
SET PAGESIZE 50
SET LINESIZE 150

CREATE OR REPLACE PROCEDURE ch13_exam_crt_table_proc (
    pv_src_table IN VARCHAR2
)
IS
    v_src_table VARCHAR2(30);
    v_new_table VARCHAR2(30);
    v_sql VARCHAR2(1000);
BEGIN
    v_src_table := DBMS_ASSERT.SIMPLE_SQL_NAME(UPPER(TRIM(pv_src_table)));
    v_new_table := DBMS_ASSERT.SIMPLE_SQL_NAME(v_src_table || '_NEW');

    v_sql := 'CREATE TABLE ' || v_new_table ||
             ' AS SELECT * FROM ' || v_src_table || ' WHERE 1 = 2';

    EXECUTE IMMEDIATE v_sql;
    DBMS_OUTPUT.PUT_LINE('생성된 테이블: ' || v_new_table);
END;
/

SHOW ERRORS PROCEDURE ch13_exam_crt_table_proc

EXEC ch13_exam_crt_table_proc('DEPARTMENTS');

SELECT column_id, column_name, data_type, data_length, nullable
FROM user_tab_columns
WHERE table_name = 'DEPARTMENTS_NEW'
ORDER BY column_id;

SELECT COUNT(*) AS row_count
FROM departments_new;
