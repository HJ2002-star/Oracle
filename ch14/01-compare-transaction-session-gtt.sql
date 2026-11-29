SET SERVEROUTPUT ON
SET PAGESIZE 50
SET LINESIZE 100

CREATE GLOBAL TEMPORARY TABLE ch14_exam_tran_gtt (
    ids NUMBER,
    names VARCHAR2(50)
) ON COMMIT DELETE ROWS;

CREATE GLOBAL TEMPORARY TABLE ch14_exam_sess_gtt (
    ids NUMBER,
    names VARCHAR2(50)
) ON COMMIT PRESERVE ROWS;

DECLARE
    v_tran_before NUMBER;
    v_tran_after NUMBER;
    v_sess_before NUMBER;
    v_sess_after NUMBER;
BEGIN
    DELETE FROM ch14_exam_tran_gtt;
    DELETE FROM ch14_exam_sess_gtt;

    INSERT INTO ch14_exam_tran_gtt (ids, names)
    SELECT ids, names FROM ch13_physicist;

    INSERT INTO ch14_exam_sess_gtt (ids, names)
    SELECT ids, names FROM ch13_physicist;

    SELECT COUNT(*) INTO v_tran_before FROM ch14_exam_tran_gtt;
    SELECT COUNT(*) INTO v_sess_before FROM ch14_exam_sess_gtt;

    COMMIT;

    SELECT COUNT(*) INTO v_tran_after FROM ch14_exam_tran_gtt;
    SELECT COUNT(*) INTO v_sess_after FROM ch14_exam_sess_gtt;

    DBMS_OUTPUT.PUT_LINE('트랜잭션 GTT: COMMIT 전 ' || v_tran_before ||
                         ' / COMMIT 후 ' || v_tran_after);
    DBMS_OUTPUT.PUT_LINE('세션 GTT: COMMIT 전 ' || v_sess_before ||
                         ' / COMMIT 후 ' || v_sess_after);
END;
/

SELECT table_name, temporary, duration
FROM user_tables
WHERE table_name IN ('CH14_EXAM_TRAN_GTT', 'CH14_EXAM_SESS_GTT')
ORDER BY table_name;
