SET SERVEROUTPUT ON

CREATE OR REPLACE PACKAGE ch12_seq_pkg IS
    FUNCTION get_nextval RETURN NUMBER;
END ch12_seq_pkg;
/

CREATE OR REPLACE PACKAGE BODY ch12_seq_pkg IS
    v_current_value NUMBER := 0;

    FUNCTION get_nextval RETURN NUMBER
    IS
    BEGIN
        v_current_value := v_current_value + 1;
        RETURN v_current_value;
    END get_nextval;
END ch12_seq_pkg;
/

SHOW ERRORS PACKAGE BODY ch12_seq_pkg

BEGIN
    FOR i IN 1..3 LOOP
        DBMS_OUTPUT.PUT_LINE(ch12_seq_pkg.get_nextval());
    END LOOP;
END;
/
