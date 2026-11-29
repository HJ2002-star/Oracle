SET SERVEROUTPUT ON

CREATE OR REPLACE PACKAGE ch12_hierarchy_pkg IS
    FUNCTION get_dep_hierarchy (
        p_department_id IN departments.department_id%TYPE
    ) RETURN VARCHAR2;

    FUNCTION get_dep_hierarchy (
        p_department_id IN departments.department_id%TYPE,
        p_parent_id IN departments.parent_id%TYPE
    ) RETURN VARCHAR2;
END ch12_hierarchy_pkg;
/

CREATE OR REPLACE PACKAGE BODY ch12_hierarchy_pkg IS
    FUNCTION get_dep_hierarchy (
        p_department_id IN departments.department_id%TYPE
    ) RETURN VARCHAR2
    IS
        v_department_name departments.department_name%TYPE;
    BEGIN
        SELECT department_name
        INTO v_department_name
        FROM departments
        WHERE department_id = p_department_id;

        RETURN p_department_id || ' | ' || v_department_name;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN '해당 부서가 없습니다.';
    END get_dep_hierarchy;

    FUNCTION get_dep_hierarchy (
        p_department_id IN departments.department_id%TYPE,
        p_parent_id IN departments.parent_id%TYPE
    ) RETURN VARCHAR2
    IS
        v_result VARCHAR2(32767);
    BEGIN
        v_result := get_dep_hierarchy(p_department_id);

        FOR r_department IN (
            SELECT department_id, department_name, LEVEL AS dep_level
            FROM departments
            START WITH parent_id = p_parent_id
            CONNECT BY NOCYCLE PRIOR department_id = parent_id
            ORDER SIBLINGS BY department_id
        )
        LOOP
            IF r_department.department_id <> p_department_id THEN
                v_result := v_result || CHR(10) ||
                    LPAD(' ', 3 * r_department.dep_level) ||
                    r_department.department_id || ' | ' ||
                    r_department.department_name;
            END IF;
        END LOOP;

        RETURN v_result;
    END get_dep_hierarchy;
END ch12_hierarchy_pkg;
/

SHOW ERRORS PACKAGE BODY ch12_hierarchy_pkg

BEGIN
    DBMS_OUTPUT.PUT_LINE('매개변수 1개: 부서 조회');
    DBMS_OUTPUT.PUT_LINE(ch12_hierarchy_pkg.get_dep_hierarchy(30));
    DBMS_OUTPUT.PUT_LINE('매개변수 2개: 부서 및 하위 부서 조회');
    DBMS_OUTPUT.PUT_LINE(ch12_hierarchy_pkg.get_dep_hierarchy(30, 30));
END;
/
