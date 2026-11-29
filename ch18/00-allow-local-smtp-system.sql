SET SERVEROUTPUT ON
BEGIN
    DBMS_NETWORK_ACL_ADMIN.CREATE_ACL(
        acl => 'ch18_local_smtp.xml',
        description => 'Chapter 18 local SMTP test',
        principal => 'ORA_USER',
        is_grant => TRUE,
        privilege => 'connect'
    );
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -46212 THEN
            RAISE;
        END IF;
END;
/
BEGIN
    DBMS_NETWORK_ACL_ADMIN.ASSIGN_ACL(
        acl => 'ch18_local_smtp.xml',
        host => '127.0.0.1',
        lower_port => 2525,
        upper_port => 2525
    );
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Local SMTP access ready: ORA_USER -> 127.0.0.1:2525');
END;
/