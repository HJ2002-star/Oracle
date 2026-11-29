SET SERVEROUTPUT ON
SET PAGESIZE 50
SET LINESIZE 100
COLUMN job_id FORMAT A12
COLUMN job_title FORMAT A35

DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM user_tables
    WHERE table_name = 'EMP_BULK';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE '
            CREATE TABLE emp_bulk (
                bulk_id NUMBER NOT NULL,
                employee_id NUMBER(6) NOT NULL,
                emp_name VARCHAR2(80) NOT NULL,
                email VARCHAR2(50),
                phone_number VARCHAR2(30),
                hire_date DATE NOT NULL,
                salary NUMBER(8,2),
                manager_id NUMBER(6),
                commission_pct NUMBER(2,2),
                retire_date DATE,
                department_id NUMBER(6),
                job_id VARCHAR2(10),
                dep_name VARCHAR2(100),
                job_title VARCHAR2(80)
            )';
    END IF;
END;
/

DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM emp_bulk;

    IF v_count = 0 THEN
        INSERT INTO emp_bulk (
            bulk_id, employee_id, emp_name, email, phone_number,
            hire_date, salary, manager_id, commission_pct,
            retire_date, department_id, job_id
        )
        SELECT n.bulk_id, e.employee_id, e.emp_name, e.email, e.phone_number,
               e.hire_date, e.salary, e.manager_id, e.commission_pct,
               e.retire_date, e.department_id, e.job_id
        FROM employees e
        CROSS JOIN (SELECT LEVEL AS bulk_id FROM dual CONNECT BY LEVEL <= 1000) n;

        DBMS_OUTPUT.PUT_LINE('실습 데이터 생성 건수: ' || SQL%ROWCOUNT);
        COMMIT;
    END IF;
END;
/

DECLARE
    v_count NUMBER;
    v_started NUMBER;
BEGIN
    v_started := DBMS_UTILITY.GET_TIME;

    UPDATE emp_bulk
    SET job_title = fn_ch16_job_title_cache(job_id);

    v_count := SQL%ROWCOUNT;
    COMMIT;

    DBMS_OUTPUT.PUT_LINE('JOB_TITLE 갱신 건수: ' || v_count);
    DBMS_OUTPUT.PUT_LINE('소요 시간(초): ' ||
        TO_CHAR((DBMS_UTILITY.GET_TIME - v_started) / 100, 'FM999990.00'));
END;
/

SELECT job_id, job_title, COUNT(*) AS row_count
FROM emp_bulk
WHERE job_id IN ('IT_PROG', 'SA_REP', 'SH_CLERK')
GROUP BY job_id, job_title
ORDER BY job_id;

SELECT COUNT(*) AS mismatch_count
FROM emp_bulk e
JOIN jobs j ON j.job_id = e.job_id
WHERE e.job_title IS NULL OR e.job_title <> j.job_title;
