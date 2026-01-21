-------------------------------------------
--ALTER TABLE VENTES ADD ImageTicket BLOB;
-------------------------------------------

-- Dans GAMES_USER



--------------------------------------------------------------------------------------
CREATE OR REPLACE DIRECTORY IMAGES_DIR AS '/media/sf_ProjetSGBD/images';


DECLARE
    v_bfile BFILE;
    v_blob BLOB;
BEGIN
    FOR rec IN (SELECT IdVente FROM VENTES) LOOP
        
        UPDATE VENTES 
        SET ImageTicket = EMPTY_BLOB() 
        WHERE IdVente = rec.IdVente
        RETURNING ImageTicket INTO v_blob;
        
        
        v_bfile := BFILENAME('IMAGES_DIR', 'ticket.jpg');
        DBMS_LOB.FILEOPEN(v_bfile, DBMS_LOB.FILE_READONLY);
        DBMS_LOB.LOADFROMFILE(v_blob, v_bfile, DBMS_LOB.GETLENGTH(v_bfile));
        DBMS_LOB.FILECLOSE(v_bfile);
    END LOOP;
    
    COMMIT;
END;




--------------------------------------------------------------------------------------
-- tests
--SELECT IdVente, DBMS_LOB.GETLENGTH(ImageTicket) as TailleImage 
--FROM VENTES 
--WHERE ROWNUM <= 5;


--SELECT IdVente, SUBSTR(base64encode(ImageTicket), 1, 50) as Base64Debut
--FROM VENTES
--WHERE ROWNUM <= 1;



