SET SERVEROUTPUT ON
SET PAGESIZE 50
SET LINESIZE 100
COLUMN program_name FORMAT A20
COLUMN state FORMAT A10
COLUMN log_desc FORMAT A35

DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM user_tables
    WHERE table_name = 'PROGRAM_LOG';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE '
            CREATE TABLE program_log (
                log_id NUMBER,
                program_name VARCHAR2(100),
                parameters VARCHAR2(500),
                state VARCHAR2(10),
                start_time TIMESTAMP,
                end_time TIMESTAMP,
                log_desc VARCHAR2(2000)
            )';
    END IF;

    SELECT COUNT(*) INTO v_count FROM user_sequences
    WHERE sequence_name = 'PRG_LOG_SEQ';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE
            'CREATE SEQUENCE prg_log_seq START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE';
    END IF;
END;
/

CREATE OR REPLACE PROCEDURE ch17_write_log_prc (
    p_log_id IN OUT NUMBER,
    p_program_name IN VARCHAR2,
    p_parameters IN VARCHAR2,
    p_state IN VARCHAR2,
    p_log_desc IN VARCHAR2 DEFAULT NULL
)
IS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    IF p_state = 'Running' THEN
        p_log_id := prg_log_seq.NEXTVAL;

        INSERT INTO program_log (
            log_id, program_name, parameters, state, start_time, log_desc
        ) VALUES (
            p_log_id, p_program_name, p_parameters, p_state,
            SYSTIMESTAMP, SUBSTR(p_log_desc, 1, 500)
        );
    ELSIF p_state IN ('Completed', 'Error') THEN
        UPDATE program_log
        SET state = p_state,
            end_time = SYSTIMESTAMP,
            log_desc = SUBSTR(p_log_desc, 1, 500)
        WHERE log_id = p_log_id;

        IF SQL%ROWCOUNT = 0 THEN
            RAISE_APPLICATION_ERROR(-20001, '갱신할 로그가 없습니다.');
        END IF;
    ELSE
        RAISE_APPLICATION_ERROR(-20002, '지원하지 않는 로그 상태입니다.');
    END IF;

    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

SHOW ERRORS PROCEDURE ch17_write_log_prc

DECLARE
    v_log_id NUMBER;
    v_count NUMBER;
BEGIN
    ch17_write_log_prc(v_log_id, 'CH17_LOG_TEST', 'test=autonomous',
                      'Running', '로그 기록 시작');
    ch17_write_log_prc(v_log_id, 'CH17_LOG_TEST', 'test=autonomous',
                      'Completed', '외부 ROLLBACK 후에도 로그 유지');

    ROLLBACK;

    SELECT COUNT(*) INTO v_count
    FROM program_log
    WHERE log_id = v_log_id;

    DBMS_OUTPUT.PUT_LINE('생성된 로그 ID: ' || v_log_id);
    DBMS_OUTPUT.PUT_LINE('외부 ROLLBACK 후 남은 로그 수: ' || v_count);
END;
/

SELECT log_id, program_name, state, log_desc
FROM program_log
WHERE log_id = (
    SELECT MAX(log_id) FROM program_log WHERE program_name = 'CH17_LOG_TEST'
);
