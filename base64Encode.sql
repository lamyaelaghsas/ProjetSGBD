
-- Dans GAMES_USER



--------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION base64encode(p_blob IN BLOB) RETURN CLOB

IS
    l_clob CLOB;
    l_step PLS_INTEGER := 12000; -- make sure you set a multiple of 3 not higher than 24573
BEGIN
    IF(p_blob IS NOT NULL) THEN
        FOR i IN 0 .. TRUNC((DBMS_LOB.getlength(p_blob) - 1 )/l_step) LOOP
            l_clob := l_clob || 
            REPLACE(
            REPLACE(
                UTL_RAW.CAST_TO_VARCHAR2(UTL_ENCODE.BASE64_ENCODE(DBMS_LOB.SUBSTR(p_blob, l_step, i * l_step + 1))),
                CHR(10)),
            CHR(13)
            );
        END LOOP;
    END IF;
    RETURN l_clob;
END base64encode;
