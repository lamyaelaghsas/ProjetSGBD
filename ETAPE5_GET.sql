--------------------------------------------------------------------------------------
--!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
--NOTE : Les procédures GET et POST sont fonctionnelles en PL/SQL.
--L'activation REST via ORDS n'a pas fonctionné .
--!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
--------------------------------------------------------------------------------------
-- GET


CREATE OR REPLACE PROCEDURE get_vente(id_vente_param IN NUMBER) AS
    v_id        VENTES.IdVente%TYPE;
    v_date      VENTES.DateAchat%TYPE;
    v_client    VARCHAR2(200);
    v_magasin   MAGASINS.NomMagasin%TYPE;
    v_libelle   ARTICLES.LibelleArticle%TYPE;
    v_console   ARTICLES.Console%TYPE;
    v_quantite  LIGNES_VENTES.Quantite%TYPE;
    v_prix      LIGNES_VENTES.Prix%TYPE;
    
    CURSOR c_articles IS
        SELECT a.LibelleArticle, a.Console, lv.Quantite, lv.Prix
        FROM LIGNES_VENTES lv
        JOIN ARTICLES a ON lv.IdArticle = a.IdArticle AND lv.Console = a.Console
        WHERE lv.IdVente = id_vente_param;
        
    CURSOR c_articles_bd2 IS
        SELECT a.LibelleArticle, a.Console, lv.Quantite, lv.Prix
        FROM LIGNES_VENTES@LINK_BD2 lv
        JOIN ARTICLES@LINK_BD2 a ON lv.IdArticle = a.IdArticle AND lv.Console = a.Console
        WHERE lv.IdVente = id_vente_param;
        
    v_found BOOLEAN := FALSE;
    
    
BEGIN
    -- Récupérer infos vente BD1
    BEGIN
        SELECT v.IdVente, v.DateAchat, 
               c.PrenomClient || ' ' || c.NomClient,
               m.NomMagasin
        INTO v_id, v_date, v_client, v_magasin
        FROM VENTES v
        JOIN CLIENTS c ON v.IdClient = c.IdClient
        JOIN MAGASINS m ON v.IdMagasin = m.IdMagasin
        WHERE v.IdVente = id_vente_param;
        v_found := TRUE;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;
    END;
    
    -- Si pas trouvé, chercher BD2
    IF NOT v_found THEN
        SELECT v.IdVente, v.DateAchat,
               c.PrenomClient || ' ' || c.NomClient,
               m.NomMagasin
        INTO v_id, v_date, v_client, v_magasin
        FROM VENTES@LINK_BD2 v
        JOIN CLIENTS@LINK_BD2 c ON v.IdClient = c.IdClient
        JOIN MAGASINS@LINK_BD2 m ON v.IdMagasin = m.IdMagasin
        WHERE v.IdVente = id_vente_param;
    END IF;
    
    -- Afficher infos
    DBMS_OUTPUT.PUT_LINE('=== VENTE #' || v_id || ' ===');
    DBMS_OUTPUT.PUT_LINE('Date: ' || v_date);
    DBMS_OUTPUT.PUT_LINE('Client: ' || v_client);
    DBMS_OUTPUT.PUT_LINE('Magasin: ' || v_magasin);
    DBMS_OUTPUT.PUT_LINE('--- Articles ---');
    
    -- Afficher articles BD1
    FOR rec IN c_articles LOOP
        DBMS_OUTPUT.PUT_LINE(rec.Quantite || 'x ' || rec.LibelleArticle || 
                             ' (' || rec.Console || ') - ' || rec.Prix || '€');
    END LOOP;
    
    -- Si pas d'articles BD1, essayer BD2
    IF NOT c_articles%ISOPEN OR c_articles%NOTFOUND THEN
        FOR rec IN c_articles_bd2 LOOP
            DBMS_OUTPUT.PUT_LINE(rec.Quantite || 'x ' || rec.LibelleArticle || 
                                 ' (' || rec.Console || ') - ' || rec.Prix || '€');
        END LOOP;
    END IF;
END get_vente;




--------------------------------------------------------------------------------------
--test
--SET SERVEROUTPUT ON;
--
--ACCEPT p_id PROMPT 'Entrez ID vente : '
--
--BEGIN
--    get_vente(&p_id);
--END;
--
----SELECT * FROM VENTES;














