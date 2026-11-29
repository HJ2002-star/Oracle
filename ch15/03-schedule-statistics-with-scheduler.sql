SET SERVEROUTPUT ON
SET PAGESIZE 50
SET LINESIZE 100
COLUMN job_name FORMAT A22
COLUMN state FORMAT A12
COLUMN next_run FORMAT A25
COLUMN repeat_interval FORMAT A70

DECLARE
    v_count NUMBER;
    v_start_date DATE;
BEGIN
    v_start_date := TRUNC(SYSDATE) + 17 / 24;
    IF v_start_date <= SYSDATE THEN
        v_start_date := v_start_date + 1;
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM user_scheduler_jobs
    WHERE job_name = 'CH15_STATS_JOB';

    IF v_count = 0 THEN
        DBMS_SCHEDULER.CREATE_JOB(
            job_name => 'CH15_STATS_JOB',
            job_type => 'STORED_PROCEDURE',
            job_action => 'CH15_EXAMPLE1_PRC',
            start_date => FROM_TZ(CAST(v_start_date AS TIMESTAMP), 'Asia/Seoul'),
            repeat_interval => 'FREQ=DAILY;BYHOUR=17;BYMINUTE=0;BYSECOND=0',
            enabled => TRUE,
            auto_drop => FALSE
        );
        DBMS_OUTPUT.PUT_LINE('스케줄러 잡 등록 완료: CH15_STATS_JOB');
    ELSE
        DBMS_OUTPUT.PUT_LINE('이미 등록된 스케줄러 잡: CH15_STATS_JOB');
    END IF;
END;
/

SELECT job_name, enabled, state,
       TO_CHAR(next_run_date AT TIME ZONE 'Asia/Seoul',
               'YYYY-MM-DD HH24:MI:SS') AS next_run
FROM user_scheduler_jobs
WHERE job_name = 'CH15_STATS_JOB';

SELECT job_name, repeat_interval
FROM user_scheduler_jobs
WHERE job_name = 'CH15_STATS_JOB';
