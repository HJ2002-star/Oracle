SET PAGESIZE 50
SET LINESIZE 100
COLUMN job_id FORMAT A12
COLUMN job_title FORMAT A35
COLUMN cached_job_title FORMAT A35

CREATE OR REPLACE FUNCTION fn_ch16_job_title_cache (
    p_job_id IN jobs.job_id%TYPE
) RETURN VARCHAR2
RESULT_CACHE
IS
    v_job_title jobs.job_title%TYPE;
BEGIN
    SELECT job_title
    INTO v_job_title
    FROM jobs
    WHERE job_id = p_job_id;

    RETURN v_job_title;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END;
/

SHOW ERRORS FUNCTION fn_ch16_job_title_cache

SELECT job_id, fn_ch16_job_title_cache(job_id) AS cached_job_title
FROM jobs
WHERE job_id IN ('IT_PROG', 'SA_REP', 'SH_CLERK')
ORDER BY job_id;

SELECT fn_ch16_job_title_cache('IT_PROG') AS cached_job_title
FROM dual;
