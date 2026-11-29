SET SERVEROUTPUT ON
SET PAGESIZE 50
SET LINESIZE 100
COLUMN record_type FORMAT A15

CREATE TABLE ch17_block_commit_demo (
    record_type VARCHAR2(20)
);

BEGIN
    INSERT INTO ch17_block_commit_demo VALUES ('BUSINESS');

    BEGIN
        INSERT INTO ch17_block_commit_demo VALUES ('LOG');
        COMMIT;
    END;

    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('내부 블록 COMMIT 후 외부 블록 ROLLBACK 실행');
END;
/

SELECT record_type, COUNT(*) AS remaining_count
FROM ch17_block_commit_demo
GROUP BY record_type
ORDER BY record_type;
