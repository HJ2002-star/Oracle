SET PAGESIZE 100
SET LINESIZE 100
COLUMN search_method FORMAT A20
COLUMN name FORMAT A40
COLUMN type FORMAT A15

SELECT 'DEPENDENCY' AS search_method, name, type
FROM user_dependencies
WHERE referenced_owner = USER
  AND referenced_name = 'EMPLOYEES'
  AND referenced_type = 'TABLE'
  AND type IN ('PROCEDURE', 'FUNCTION', 'PACKAGE', 'PACKAGE BODY', 'TRIGGER', 'TYPE BODY')
ORDER BY type, name;

SELECT DISTINCT 'SOURCE_TEXT' AS search_method, name, type
FROM user_source
WHERE UPPER(text) LIKE '%EMPLOYEES%'
ORDER BY type, name;
