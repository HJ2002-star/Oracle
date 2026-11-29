SET SERVEROUTPUT ON
SET PAGESIZE 50
SET LINESIZE 100
COLUMN job_name FORMAT A22
COLUMN program_name FORMAT A22
COLUMN schedule_name FORMAT A22
COLUMN state FORMAT A12
COLUMN next_run FORMAT A19
COLUMN repeat_interval FORMAT A55

DECLARE
    v_count NUMBER;
    v_start_date DATE;
BEGIN
    v_start_date := TRUNC(SYSDATE) + 17 / 24;
    IF v_start_date <= SYSDATE THEN
        v_start_date := v_start_date + 1;
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM user_scheduler_programs
    WHERE program_name = 'CH15_STATS_PROGRAM';

    IF v_count = 0 THEN
        DBMS_SCHEDULER.CREATE_PROGRAM(
            program_name => 'CH15_STATS_PROGRAM',
            program_type => 'STORED_PROCEDURE',
            program_action => 'CH15_EXAMPLE1_PRC',
            number_of_arguments => 0,
            enabled => TRUE
        );
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM user_scheduler_schedules
    WHERE schedule_name = 'CH15_STATS_SCHEDULE';

    IF v_count = 0 THEN
        DBMS_SCHEDULER.CREATE_SCHEDULE(
            schedule_name => 'CH15_STATS_SCHEDULE',
            start_date => FROM_TZ(CAST(v_start_date AS TIMESTAMP), 'Asia/Seoul'),
            repeat_interval => 'FREQ=DAILY;BYHOUR=17;BYMINUTE=0;BYSECOND=0'
        );
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM user_scheduler_jobs
    WHERE job_name = 'CH15_STATS_LINKED_JOB';

    IF v_count = 0 THEN
        DBMS_SCHEDULER.CREATE_JOB(
            job_name => 'CH15_STATS_LINKED_JOB',
            program_name => 'CH15_STATS_PROGRAM',
            schedule_name => 'CH15_STATS_SCHEDULE',
            enabled => TRUE,
            auto_drop => FALSE
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE('프로그램, 스케줄, 잡 연결 완료');
END;
/

SELECT job_name, program_name, schedule_name
FROM user_scheduler_jobs
WHERE job_name = 'CH15_STATS_LINKED_JOB';

SELECT job_name, enabled, state,
       TO_CHAR(next_run_date AT TIME ZONE 'Asia/Seoul',
               'YYYY-MM-DD HH24:MI:SS') AS next_run
FROM user_scheduler_jobs
WHERE job_name = 'CH15_STATS_LINKED_JOB';

SELECT schedule_name, repeat_interval
FROM user_scheduler_schedules
WHERE schedule_name = 'CH15_STATS_SCHEDULE';
