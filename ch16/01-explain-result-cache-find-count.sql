SET SERVEROUTPUT ON

CREATE OR REPLACE FUNCTION fn_ch16_depname_cache (
    p_department_id IN departments.department_id%TYPE
) RETURN VARCHAR2
RESULT_CACHE
IS
    v_department_name departments.department_name%TYPE;
BEGIN
    SELECT department_name INTO v_department_name
    FROM departments
    WHERE department_id = p_department_id;

    RETURN v_department_name;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END;
/

SHOW ERRORS FUNCTION fn_ch16_depname_cache

DECLARE
    v_find_before NUMBER;
    v_find_after NUMBER;
    v_calls NUMBER := 0;
    v_key_count NUMBER;
    v_name departments.department_name%TYPE;
BEGIN
    SELECT COUNT(*) INTO v_key_count
    FROM (SELECT DISTINCT department_id FROM employees);

    SELECT TO_NUMBER(value) INTO v_find_before
    FROM v$result_cache_statistics
    WHERE name = 'Find Count';

    FOR r_employee IN (
        SELECT department_id FROM employees ORDER BY employee_id
    ) LOOP
        FOR i IN 1..1000 LOOP
            v_name := fn_ch16_depname_cache(r_employee.department_id);
            v_calls := v_calls + 1;
        END LOOP;
    END LOOP;

    SELECT TO_NUMBER(value) INTO v_find_after
    FROM v$result_cache_statistics
    WHERE name = 'Find Count';

    DBMS_OUTPUT.PUT_LINE('전체 함수 호출 수: ' || v_calls);
    DBMS_OUTPUT.PUT_LINE('NULL 포함 부서번호 종류 수: ' || v_key_count);
    DBMS_OUTPUT.PUT_LINE('최초 캐시 생성 후 예상 적중 수: ' || (v_calls - v_key_count));
    DBMS_OUTPUT.PUT_LINE('실제 Find Count 증가량: ' || (v_find_after - v_find_before));
END;
/
