SET SERVEROUTPUT ON

CREATE GLOBAL TEMPORARY TABLE ch14_exam_salary_gtt (
    department_id NUMBER,
    employee_count NUMBER,
    total_salary NUMBER
) ON COMMIT DELETE ROWS;

DECLARE
    v_before_count NUMBER;
    v_after_count NUMBER;
BEGIN
    INSERT INTO ch14_exam_salary_gtt (
        department_id, employee_count, total_salary
    )
    SELECT department_id, COUNT(*), SUM(NVL(salary, 0))
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id;

    SELECT COUNT(*) INTO v_before_count
    FROM ch14_exam_salary_gtt;

    DBMS_OUTPUT.PUT_LINE('부서별 급여 집계 중간 결과 활용');
    DBMS_OUTPUT.PUT_LINE('부서번호 | 사원 수 | 급여 합계');

    FOR r_department IN (
        SELECT department_id, employee_count, total_salary
        FROM ch14_exam_salary_gtt
        WHERE total_salary >= 100000
        ORDER BY department_id
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            r_department.department_id || ' | ' ||
            r_department.employee_count || ' | ' ||
            r_department.total_salary
        );
    END LOOP;

    COMMIT;

    SELECT COUNT(*) INTO v_after_count
    FROM ch14_exam_salary_gtt;

    DBMS_OUTPUT.PUT_LINE('COMMIT 전 중간 결과 행 수: ' || v_before_count);
    DBMS_OUTPUT.PUT_LINE('COMMIT 후 중간 결과 행 수: ' || v_after_count);
END;
/
