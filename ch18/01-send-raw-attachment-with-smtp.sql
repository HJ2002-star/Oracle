SET SERVEROUTPUT ON
SET DEFINE OFF
DECLARE
    PROCEDURE send_attach_raw(
        sender IN VARCHAR2,
        recipients IN VARCHAR2,
        cc IN VARCHAR2 DEFAULT NULL,
        bcc IN VARCHAR2 DEFAULT NULL,
        subject IN VARCHAR2 DEFAULT NULL,
        message IN VARCHAR2 DEFAULT NULL,
        mime_type IN VARCHAR2 DEFAULT 'text/plain; charset=us-ascii',
        priority IN PLS_INTEGER DEFAULT 3,
        attachment IN RAW,
        att_inline IN BOOLEAN DEFAULT TRUE,
        att_mime_type IN VARCHAR2 DEFAULT 'text/plain; charset=us-ascii',
        att_filename IN VARCHAR2 DEFAULT NULL
    ) IS
        v_conn UTL_SMTP.connection;
        v_connected BOOLEAN := FALSE;
        v_crlf CONSTANT VARCHAR2(2) := CHR(13) || CHR(10);
        v_boundary CONSTANT VARCHAR2(60) := '----CH18_' || RAWTOHEX(SYS_GUID());
        v_alphabet CONSTANT VARCHAR2(64) :=
            'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
        v_hex VARCHAR2(32767);
        v_line VARCHAR2(76);
        v_bytes PLS_INTEGER;
        v_a PLS_INTEGER;
        v_b PLS_INTEGER;
        v_c PLS_INTEGER;
        v_position PLS_INTEGER := 1;
        v_disposition VARCHAR2(20);

        PROCEDURE put_line(p_text VARCHAR2) IS
        BEGIN
            UTL_SMTP.WRITE_DATA(v_conn, p_text || v_crlf);
        END;

        PROCEDURE add_recipients(p_addresses VARCHAR2) IS
            v_address VARCHAR2(1000);
            v_index PLS_INTEGER := 1;
        BEGIN
            LOOP
                v_address := TRIM(REGEXP_SUBSTR(p_addresses, '[^,]+', 1, v_index));
                EXIT WHEN v_address IS NULL;
                UTL_SMTP.RCPT(v_conn, v_address);
                v_index := v_index + 1;
            END LOOP;
        END;
    BEGIN
        IF LENGTH(attachment) > 16000 THEN
            RAISE_APPLICATION_ERROR(-20018,
                'This exercise block supports RAW attachments up to 16000 bytes.');
        END IF;
        v_hex := RAWTOHEX(attachment);
        v_bytes := NVL(LENGTH(v_hex), 0) / 2;
        v_conn := UTL_SMTP.OPEN_CONNECTION('127.0.0.1', 2525, 15);
        v_connected := TRUE;
        UTL_SMTP.HELO(v_conn, 'localhost');
        UTL_SMTP.MAIL(v_conn, sender);
        add_recipients(recipients);
        add_recipients(cc);
        add_recipients(bcc);
        UTL_SMTP.OPEN_DATA(v_conn);
        put_line('From: ' || sender);
        put_line('To: ' || recipients);
        IF cc IS NOT NULL THEN
            put_line('Cc: ' || cc);
        END IF;
        put_line('Subject: ' || subject);
        IF priority IS NOT NULL THEN
            put_line('X-Priority: ' || priority);
        END IF;
        put_line('MIME-Version: 1.0');
        put_line('Content-Type: multipart/mixed; boundary="' || v_boundary || '"');
        put_line(NULL);
        put_line('--' || v_boundary);
        put_line('Content-Type: ' || mime_type);
        put_line('Content-Transfer-Encoding: 7bit');
        put_line(NULL);
        IF message IS NOT NULL THEN
            UTL_SMTP.WRITE_DATA(v_conn, message);
        END IF;
        put_line(NULL);
        put_line('--' || v_boundary);
        put_line('Content-Type: ' || att_mime_type);
        put_line('Content-Transfer-Encoding: base64');
        IF att_inline THEN
            v_disposition := 'inline';
        ELSE
            v_disposition := 'attachment';
        END IF;
        IF att_filename IS NOT NULL THEN
            put_line('Content-Disposition: ' || v_disposition ||
                '; filename="' || att_filename || '"');
        ELSE
            put_line('Content-Disposition: ' || v_disposition);
        END IF;
        put_line(NULL);
        WHILE v_position <= v_bytes LOOP
            v_a := TO_NUMBER(SUBSTR(v_hex, v_position * 2 - 1, 2), 'XX');
            v_b := NVL(TO_NUMBER(SUBSTR(v_hex, v_position * 2 + 1, 2), 'XX'), 0);
            v_c := NVL(TO_NUMBER(SUBSTR(v_hex, v_position * 2 + 3, 2), 'XX'), 0);
            v_line := v_line ||
                SUBSTR(v_alphabet, TRUNC(v_a / 4) + 1, 1) ||
                SUBSTR(v_alphabet, MOD(v_a, 4) * 16 + TRUNC(v_b / 16) + 1, 1);
            IF v_position + 1 <= v_bytes THEN
                v_line := v_line ||
                    SUBSTR(v_alphabet, MOD(v_b, 16) * 4 + TRUNC(v_c / 64) + 1, 1);
            ELSE
                v_line := v_line || '=';
            END IF;
            IF v_position + 2 <= v_bytes THEN
                v_line := v_line || SUBSTR(v_alphabet, MOD(v_c, 64) + 1, 1);
            ELSE
                v_line := v_line || '=';
            END IF;
            IF LENGTH(v_line) = 76 THEN
                put_line(v_line);
                v_line := NULL;
            END IF;
            v_position := v_position + 3;
        END LOOP;
        IF v_line IS NOT NULL THEN
            put_line(v_line);
        END IF;
        put_line('--' || v_boundary || '--');
        UTL_SMTP.CLOSE_DATA(v_conn);
        UTL_SMTP.QUIT(v_conn);
        v_connected := FALSE;
    EXCEPTION
        WHEN OTHERS THEN
            IF v_connected THEN
                BEGIN
                    UTL_SMTP.QUIT(v_conn);
                EXCEPTION
                    WHEN OTHERS THEN NULL;
                END;
            END IF;
            RAISE;
    END;
BEGIN
    send_attach_raw(
        sender => 'sender@example.test',
        recipients => 'receiver@example.test',
        cc => 'cc@example.test',
        bcc => 'bcc@example.test',
        subject => 'Chapter 18-1 RAW attachment test',
        message => 'Hello. The attached file was sent using UTL_SMTP.',
        priority => 3,
        attachment => HEXTORAW('48656C6C6F2066726F6D204F7261636C652055544C5F534D54502E0D0A'),
        att_inline => FALSE,
        att_mime_type => 'text/plain; charset=us-ascii',
        att_filename => 'chapter18.txt'
    );
    DBMS_OUTPUT.PUT_LINE('SMTP server accepted the test message.');
    DBMS_OUTPUT.PUT_LINE('Attachment: chapter18.txt');
    DBMS_OUTPUT.PUT_LINE('Attachment text: Hello from Oracle UTL_SMTP.');
END;
/