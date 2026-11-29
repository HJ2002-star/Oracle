SET SERVEROUTPUT ON
SET PAGESIZE 50
SET LINESIZE 100
COLUMN next_run FORMAT A19
COLUMN what FORMAT A25
COLUMN interval FORMAT A25

DECLARE
    v_job NUMBER;
    v_next_date DATE;
BEGIN
    v_next_date := TRUNC(SYSDATE) + 17 / 24;
    IF v_next_date <= SYSDATE THEN
        v_next_date := v_next_date + 1;
    END IF;

    SELECT MIN(job) INTO v_job
    FROM user_jobs
    WHERE what = 'ch15_example1_prc;';

    IF v_job IS NULL THEN
        DBMS_JOB.SUBMIT(
            job => v_job,
            what => 'ch15_example1_prc;',
            next_date => v_next_date,
            interval => 'TRUNC(SYSDATE + 1) + 17/24'
        );
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('등록된 JOB 번호: ' || v_job);
    ELSE
        DBMS_OUTPUT.PUT_LINE('이미 등록된 JOB 번호: ' || v_job);
    END IF;
END;
/

SELECT job, what, TO_CHAR(next_date, 'YYYY-MM-DD HH24:MI:SS') AS next_run,
       interval, broken
FROM user_jobs
WHERE what = 'ch15_example1_prc;';
