SET PAGESIZE 50
SET LINESIZE 100
COLUMN function_type FORMAT A15

CREATE OR REPLACE FUNCTION ch14_normal_numbers
RETURN SYS.ODCINUMBERLIST
IS
    v_numbers SYS.ODCINUMBERLIST := SYS.ODCINUMBERLIST();
BEGIN
    FOR i IN 1..5 LOOP
        v_numbers.EXTEND;
        v_numbers(v_numbers.COUNT) := i;
    END LOOP;

    RETURN v_numbers;
END;
/

SHOW ERRORS FUNCTION ch14_normal_numbers

CREATE OR REPLACE FUNCTION ch14_piped_numbers
RETURN SYS.ODCINUMBERLIST PIPELINED
IS
BEGIN
    FOR i IN 1..5 LOOP
        PIPE ROW(i);
    END LOOP;

    RETURN;
END;
/

SHOW ERRORS FUNCTION ch14_piped_numbers

SELECT 'NORMAL' AS function_type, column_value AS num
FROM TABLE(ch14_normal_numbers())
UNION ALL
SELECT 'PIPELINED' AS function_type, column_value AS num
FROM TABLE(ch14_piped_numbers())
ORDER BY function_type, num;

SELECT column_value AS even_number
FROM TABLE(ch14_piped_numbers())
WHERE MOD(column_value, 2) = 0
ORDER BY column_value;
