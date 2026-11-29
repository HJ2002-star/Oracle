SET SERVEROUTPUT ON SIZE UNLIMITED
SET DEFINE OFF
SET LINESIZE 100
SET PAGESIZE 50
DECLARE
    v_original VARCHAR2(200) := 'Oracle Chapter 19 encryption test';
    v_key RAW(32) := DBMS_CRYPTO.RANDOMBYTES(32);
    v_iv RAW(16) := DBMS_CRYPTO.RANDOMBYTES(16);
    v_suite PLS_INTEGER := DBMS_CRYPTO.ENCRYPT_AES256
                         + DBMS_CRYPTO.CHAIN_CBC
                         + DBMS_CRYPTO.PAD_PKCS5;
    v_plain_raw RAW(2000);
    v_encrypted RAW(2000);
    v_decrypted RAW(2000);
    v_restored VARCHAR2(200);
BEGIN
    v_plain_raw := UTL_I18N.STRING_TO_RAW(v_original, 'AL32UTF8');
    v_encrypted := DBMS_CRYPTO.ENCRYPT(
        src => v_plain_raw,
        typ => v_suite,
        key => v_key,
        iv => v_iv
    );
    v_decrypted := DBMS_CRYPTO.DECRYPT(
        src => v_encrypted,
        typ => v_suite,
        key => v_key,
        iv => v_iv
    );
    v_restored := UTL_I18N.RAW_TO_CHAR(v_decrypted, 'AL32UTF8');

    DBMS_OUTPUT.PUT_LINE('Chapter 19-1: Data encryption and decryption');
    DBMS_OUTPUT.PUT_LINE('Algorithm: AES-256 / CBC / PKCS5');
    DBMS_OUTPUT.PUT_LINE('Original: ' || v_original);
    DBMS_OUTPUT.PUT_LINE('Encrypted (HEX):');
    FOR i IN 0 .. TRUNC((LENGTH(RAWTOHEX(v_encrypted)) - 1) / 64) LOOP
        DBMS_OUTPUT.PUT_LINE(SUBSTR(RAWTOHEX(v_encrypted), i * 64 + 1, 64));
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('Decrypted: ' || v_restored);
    IF v_decrypted = v_plain_raw AND v_restored = v_original THEN
        DBMS_OUTPUT.PUT_LINE('Original = decrypted: PASS');
    ELSE
        RAISE_APPLICATION_ERROR(-20019, 'Decryption does not match original data.');
    END IF;
    IF v_encrypted = v_plain_raw THEN
        RAISE_APPLICATION_ERROR(-20020, 'Ciphertext unexpectedly equals plaintext.');
    END IF;
    DBMS_OUTPUT.PUT_LINE('Ciphertext differs from plaintext: PASS');
END;
/