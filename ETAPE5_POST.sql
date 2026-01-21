--------------------------------------------------------------------------------------
--!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
--NOTE : Les procédures GET et POST sont fonctionnelles en PL/SQL.
--L'activation REST via ORDS n'a pas fonctionné .
--!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
--------------------------------------------------------------------------------------
-- POST





CREATE OR REPLACE PROCEDURE update_magasin_cp(id_mag IN NUMBER, new_cp IN NUMBER) AS
    v_old_cp NUMBER;
BEGIN
    -- Récupérer ancien CP
    BEGIN
        SELECT CodePostalMagasin INTO v_old_cp FROM MAGASINS WHERE IdMagasin = id_mag;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            SELECT CodePostalMagasin INTO v_old_cp FROM MAGASINS@LINK_BD2 WHERE IdMagasin = id_mag;
    END;
    
    -- Si changement de BD
    IF (v_old_cp < 5000 AND new_cp >= 5000) OR (v_old_cp >= 5000 AND new_cp < 5000) THEN
        
        IF v_old_cp < 5000 AND new_cp >= 5000 THEN
            -- BD1 ? BD2
            INSERT INTO MAGASINS@LINK_BD2 SELECT * FROM MAGASINS WHERE IdMagasin = id_mag;
            UPDATE MAGASINS@LINK_BD2 SET CodePostalMagasin = new_cp WHERE IdMagasin = id_mag;
            
            INSERT INTO VENTES@LINK_BD2 (IdVente, IdClient, IdMagasin, DateAchat, URLTicket)
            SELECT IdVente, IdClient, IdMagasin, DateAchat, URLTicket FROM VENTES WHERE IdMagasin = id_mag;
            
            INSERT INTO LIGNES_VENTES@LINK_BD2 SELECT * FROM LIGNES_VENTES 
            WHERE IdVente IN (SELECT IdVente FROM VENTES WHERE IdMagasin = id_mag);
            
            DELETE FROM LIGNES_VENTES WHERE IdVente IN (SELECT IdVente FROM VENTES WHERE IdMagasin = id_mag);
            DELETE FROM VENTES WHERE IdMagasin = id_mag;
            DELETE FROM MAGASINS WHERE IdMagasin = id_mag;
        ELSE
            -- BD2 ? BD1
            INSERT INTO MAGASINS SELECT * FROM MAGASINS@LINK_BD2 WHERE IdMagasin = id_mag;
            UPDATE MAGASINS SET CodePostalMagasin = new_cp WHERE IdMagasin = id_mag;
            
            INSERT INTO VENTES (IdVente, IdClient, IdMagasin, DateAchat, URLTicket)
            SELECT IdVente, IdClient, IdMagasin, DateAchat, URLTicket FROM VENTES@LINK_BD2 WHERE IdMagasin = id_mag;
            
            INSERT INTO LIGNES_VENTES SELECT * FROM LIGNES_VENTES@LINK_BD2 
            WHERE IdVente IN (SELECT IdVente FROM VENTES@LINK_BD2 WHERE IdMagasin = id_mag);
            
            DELETE FROM LIGNES_VENTES@LINK_BD2 WHERE IdVente IN (SELECT IdVente FROM VENTES@LINK_BD2 WHERE IdMagasin = id_mag);
            DELETE FROM VENTES@LINK_BD2 WHERE IdMagasin = id_mag;
            DELETE FROM MAGASINS@LINK_BD2 WHERE IdMagasin = id_mag;
        END IF;
    ELSE
        -- Meme BD
        UPDATE MAGASINS SET CodePostalMagasin = new_cp WHERE IdMagasin = id_mag;
        UPDATE MAGASINS@LINK_BD2 SET CodePostalMagasin = new_cp WHERE IdMagasin = id_mag;
    END IF;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('CP changé : ' || v_old_cp || ' ? ' || new_cp);
END;
/



--------------------------------------------------------------------------------------
--test

--SET SERVEROUTPUT ON;
--
---- BD1 ? BD2
--ACCEPT p_id_mag2 PROMPT 'Entrez ID magasin à migrer : '
--ACCEPT p_new_cp2 PROMPT 'Entrez nouveau CP (>= 5000) : '
--
--BEGIN
--    update_magasin_cp(&p_id_mag2, &p_new_cp2);
--END;
--/
--
---- Verif
--SELECT COUNT(*) as "Dans BD1" FROM MAGASINS WHERE IdMagasin = &p_id_mag2; --0
--SELECT COUNT(*) as "Dans BD2" FROM MAGASINS@LINK_BD2 WHERE IdMagasin = &p_id_mag2; --1






















