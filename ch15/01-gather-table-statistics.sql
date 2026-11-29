SET SERVEROUTPUT ON
SET PAGESIZE 50
SET LINESIZE 100
COLUMN table_name FORMAT A30
COLUMN analyzed_at FORMAT A19

CREATE OR REPLACE PROCEDURE ch15_example1_prc
IS
    v_count NUMBER := 0;
BEGIN
    FOR r_table IN (
        SELECT table_name
        FROM user_tables
        WHERE temporary = 'N'
          AND nested = 'NO'
          AND secondary = 'N'
        ORDER BY table_name
    ) LOOP
        DBMS_STATS.GATHER_TABLE_STATS(
            ownname => USER,
            tabname => r_table.table_name
        );

        v_count := v_count + 1;
        DBMS_OUTPUT.PUT_LINE('통계 수집 완료: ' || r_table.table_name);
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('통계 수집 테이블 수: ' || v_count);
END;
/

SHOW ERRORS PROCEDURE ch15_example1_prc

EXEC ch15_example1_prc;

SELECT table_name, num_rows,
       TO_CHAR(last_analyzed, 'YYYY-MM-DD HH24:MI:SS') AS analyzed_at
FROM user_tables
WHERE table_name IN ('EMPLOYEES', 'DEPARTMENTS', 'CH13_PHYSICIST', 'CH13_PHYSICIST_NEW')
ORDER BY table_name;
