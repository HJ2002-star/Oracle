SET SERVEROUTPUT ON

CREATE OR REPLACE PACKAGE hr_pkg2 IS
    FUNCTION get_dep_name (
        p_department_id IN departments.department_id%TYPE
    ) RETURN departments.department_name%TYPE;

    PROCEDURE new_dep_proc (
        p_department_id IN departments.department_id%TYPE,
        p_department_name IN departments.department_name%TYPE,
        p_parent_id IN departments.parent_id%TYPE DEFAULT NULL
    );

    PROCEDURE del_dep_proc (
        p_department_id IN departments.department_id%TYPE
    );
END hr_pkg2;
/

CREATE OR REPLACE PACKAGE BODY hr_pkg2 IS
    FUNCTION get_dep_name (
        p_department_id IN departments.department_id%TYPE
    ) RETURN departments.department_name%TYPE
    IS
        v_department_name departments.department_name%TYPE;
    BEGIN
        SELECT department_name
        INTO v_department_name
        FROM departments
        WHERE department_id = p_department_id;

        RETURN v_department_name;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END get_dep_name;

    PROCEDURE new_dep_proc (
        p_department_id IN departments.department_id%TYPE,
        p_department_name IN departments.department_name%TYPE,
        p_parent_id IN departments.parent_id%TYPE DEFAULT NULL
    )
    IS
    BEGIN
        INSERT INTO departments (department_id, department_name, parent_id)
        VALUES (p_department_id, p_department_name, p_parent_id);

        DBMS_OUTPUT.PUT_LINE('신규 부서 입력: ' || p_department_id);
    END new_dep_proc;

    PROCEDURE del_dep_proc (
        p_department_id IN departments.department_id%TYPE
    )
    IS
        v_employee_count NUMBER;
    BEGIN
        SELECT COUNT(*)
        INTO v_employee_count
        FROM employees
        WHERE department_id = p_department_id;

        IF v_employee_count > 0 THEN
            DBMS_OUTPUT.PUT_LINE('해당 부서에 사원이 있어 삭제할 수 없습니다.');
            RETURN;
        END IF;

        DELETE FROM departments
        WHERE department_id = p_department_id;

        DBMS_OUTPUT.PUT_LINE('삭제된 부서 수: ' || SQL%ROWCOUNT);
    END del_dep_proc;
END hr_pkg2;
/

SHOW ERRORS PACKAGE BODY hr_pkg2

SAVEPOINT ch12_test;

DECLARE
    v_department_id departments.department_id%TYPE;
    v_count NUMBER;
BEGIN
    SELECT NVL(MAX(department_id), 0) + 1
    INTO v_department_id
    FROM departments;

    DBMS_OUTPUT.PUT_LINE('60번 부서명: ' || hr_pkg2.get_dep_name(60));
    hr_pkg2.new_dep_proc(v_department_id, '12장 실습부서');
    DBMS_OUTPUT.PUT_LINE('신규 부서명: ' || hr_pkg2.get_dep_name(v_department_id));
    hr_pkg2.del_dep_proc(60);
    hr_pkg2.del_dep_proc(v_department_id);

    SELECT COUNT(*) INTO v_count
    FROM departments
    WHERE department_id = v_department_id;

    DBMS_OUTPUT.PUT_LINE('실습 부서 잔여 수: ' || v_count);
END;
/

ROLLBACK TO ch12_test;

SELECT object_name, object_type, status
FROM user_objects
WHERE object_name = 'HR_PKG2'
ORDER BY object_type;
