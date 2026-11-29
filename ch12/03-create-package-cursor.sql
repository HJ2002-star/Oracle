SET SERVEROUTPUT ON

CREATE OR REPLACE PACKAGE ch12_exacur_pkg IS
    CURSOR pc_depname_cur (
        dep_id IN departments.department_id%TYPE
    ) RETURN departments%ROWTYPE;

    PROCEDURE print_dep_proc (
        p_department_id IN departments.department_id%TYPE
    );
END ch12_exacur_pkg;
/

CREATE OR REPLACE PACKAGE BODY ch12_exacur_pkg IS
    CURSOR pc_depname_cur (
        dep_id IN departments.department_id%TYPE
    ) RETURN departments%ROWTYPE
    IS
        SELECT *
        FROM departments
        WHERE department_id = dep_id;

    PROCEDURE print_dep_proc (
        p_department_id IN departments.department_id%TYPE
    )
    IS
        v_department departments%ROWTYPE;
        v_count NUMBER := 0;
    BEGIN
        IF pc_depname_cur%ISOPEN THEN
            CLOSE pc_depname_cur;
            DBMS_OUTPUT.PUT_LINE('기존에 열린 커서를 닫았습니다.');
        END IF;

        OPEN pc_depname_cur(p_department_id);

        LOOP
            FETCH pc_depname_cur INTO v_department;
            EXIT WHEN pc_depname_cur%NOTFOUND;

            DBMS_OUTPUT.PUT_LINE(
                v_department.department_id || ' | ' ||
                v_department.department_name
            );
            v_count := v_count + 1;
        END LOOP;

        CLOSE pc_depname_cur;
        DBMS_OUTPUT.PUT_LINE('조회 부서 수: ' || v_count);
    EXCEPTION
        WHEN OTHERS THEN
            IF pc_depname_cur%ISOPEN THEN
                CLOSE pc_depname_cur;
            END IF;
            RAISE;
    END print_dep_proc;
END ch12_exacur_pkg;
/

SHOW ERRORS PACKAGE BODY ch12_exacur_pkg

BEGIN
    ch12_exacur_pkg.print_dep_proc(60);
    ch12_exacur_pkg.print_dep_proc(60);

    OPEN ch12_exacur_pkg.pc_depname_cur(60);
    ch12_exacur_pkg.print_dep_proc(60);

    IF ch12_exacur_pkg.pc_depname_cur%ISOPEN THEN
        DBMS_OUTPUT.PUT_LINE('최종 커서 상태: 열림');
    ELSE
        DBMS_OUTPUT.PUT_LINE('최종 커서 상태: 닫힘');
    END IF;
END;
/
