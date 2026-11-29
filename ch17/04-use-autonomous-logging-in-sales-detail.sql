SET SERVEROUTPUT ON
SET PAGESIZE 50
SET LINESIZE 100
COLUMN program_name FORMAT A40
COLUMN state FORMAT A10
COLUMN log_desc FORMAT A70

DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM user_tables
    WHERE table_name = 'CH17_SALES_DETAIL';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE '
            CREATE TABLE ch17_sales_detail AS
            SELECT p.prod_name, c.channel_desc, u.cust_name, e.emp_name,
                   s.sales_date, s.sales_month,
                   SUM(s.quantity_sold) AS sales_qty,
                   SUM(s.amount_sold) AS sales_amt
            FROM sales s
            JOIN products p ON p.prod_id = s.prod_id
            JOIN channels c ON c.channel_id = s.channel_id
            JOIN customers u ON u.cust_id = s.cust_id
            JOIN employees e ON e.employee_id = s.employee_id
            WHERE 1 = 2
            GROUP BY p.prod_name, c.channel_desc, u.cust_name, e.emp_name,
                     s.sales_date, s.sales_month';
    END IF;
END;
/

CREATE OR REPLACE PACKAGE ch17_src_test_pkg IS
    PROCEDURE sales_detail_prc (
        ps_month IN VARCHAR2,
        pn_amt IN NUMBER,
        pn_rate IN NUMBER
    );
END ch17_src_test_pkg;
/

CREATE OR REPLACE PACKAGE BODY ch17_src_test_pkg IS
    PROCEDURE sales_detail_prc (
        ps_month IN VARCHAR2,
        pn_amt IN NUMBER,
        pn_rate IN NUMBER
    )
    IS
        v_log_id NUMBER;
        v_parameters VARCHAR2(500);
        v_deleted NUMBER;
        v_inserted NUMBER;
        v_updated NUMBER;
        v_error VARCHAR2(2000);

        PROCEDURE write_log (
            p_state IN VARCHAR2,
            p_description IN VARCHAR2
        )
        IS
        BEGIN
            ch17_write_log_prc(
                v_log_id, 'CH17_SRC_TEST_PKG.SALES_DETAIL_PRC',
                v_parameters, p_state, p_description
            );
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('로그 기록 실패: ' || SQLERRM);
        END write_log;
    BEGIN
        v_parameters := 'ps_month=' || ps_month ||
                        ', pn_amt=' || pn_amt || ', pn_rate=' || pn_rate;
        write_log('Running', '매출 처리 시작');

        DELETE FROM ch17_sales_detail WHERE sales_month = ps_month;
        v_deleted := SQL%ROWCOUNT;

        INSERT INTO ch17_sales_detail (
            prod_name, channel_desc, cust_name, emp_name,
            sales_date, sales_month, sales_qty, sales_amt
        )
        SELECT p.prod_name, c.channel_desc, u.cust_name, e.emp_name,
               s.sales_date, s.sales_month,
               SUM(s.quantity_sold), SUM(s.amount_sold)
        FROM sales s
        JOIN products p ON p.prod_id = s.prod_id
        JOIN channels c ON c.channel_id = s.channel_id
        JOIN customers u ON u.cust_id = s.cust_id
        JOIN employees e ON e.employee_id = s.employee_id
        WHERE s.sales_month = ps_month
        GROUP BY p.prod_name, c.channel_desc, u.cust_name, e.emp_name,
                 s.sales_date, s.sales_month;
        v_inserted := SQL%ROWCOUNT;

        UPDATE ch17_sales_detail
        SET sales_amt = sales_amt * (1 - pn_rate / 100)
        WHERE sales_month = ps_month AND sales_amt > pn_amt;
        v_updated := SQL%ROWCOUNT;

        COMMIT;
        write_log('Completed', 'DELETE=' || v_deleted ||
                  ', INSERT=' || v_inserted || ', UPDATE=' || v_updated);
        DBMS_OUTPUT.PUT_LINE('매출 처리 완료: ' || ps_month);
        DBMS_OUTPUT.PUT_LINE('생성 건수: ' || v_inserted || ', 할인 건수: ' || v_updated);
    EXCEPTION
        WHEN OTHERS THEN
            v_error := SQLERRM;
            ROLLBACK;
            write_log('Error', v_error);
            RAISE;
    END sales_detail_prc;
END ch17_src_test_pkg;
/

SHOW ERRORS PACKAGE BODY ch17_src_test_pkg

EXEC ch17_src_test_pkg.sales_detail_prc('199801', 1000, 10);

SELECT log_id, program_name, state
FROM program_log
WHERE log_id = (
    SELECT MAX(log_id) FROM program_log
    WHERE program_name = 'CH17_SRC_TEST_PKG.SALES_DETAIL_PRC'
);

SELECT log_desc
FROM program_log
WHERE log_id = (
    SELECT MAX(log_id) FROM program_log
    WHERE program_name = 'CH17_SRC_TEST_PKG.SALES_DETAIL_PRC'
);

SELECT sales_month, COUNT(*) AS detail_count
FROM ch17_sales_detail
WHERE sales_month = '199801'
GROUP BY sales_month;
