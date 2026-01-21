-------------------------------------------
--DROP VIEW ARTICLES_DECOMPOSE;
--DROP TABLE LIGNES_VENTES CASCADE CONSTRAINTS;
--DROP TABLE ARTICLES CASCADE CONSTRAINTS;
--DROP TABLE VENTES CASCADE CONSTRAINTS;
--DROP TABLE MAGASINS CASCADE CONSTRAINTS;
--DROP TABLE CLIENTS CASCADE CONSTRAINTS;
-------------------------------------------


-- Dans GAMES_USER




--------------------------------------------------------------------------------------
-- Table CLIENTS 
CREATE TABLE CLIENTS AS 
SELECT DISTINCT IdClient, NomClient, PrenomClient, EmailClient
FROM VENTES_EXT;

ALTER TABLE CLIENTS ADD CONSTRAINT pk_clients PRIMARY KEY (IdClient);




--------------------------------------------------------------------------------------
-- Table MAGASINS 
CREATE TABLE MAGASINS AS 
SELECT DISTINCT IdMagasin, NomMagasin, CodePostalMagasin
FROM VENTES_EXT;

ALTER TABLE MAGASINS ADD CONSTRAINT pk_magasins PRIMARY KEY (IdMagasin);




--------------------------------------------------------------------------------------
-- Table VENTES
CREATE TABLE VENTES AS 
SELECT IdVente, IdClient, IdMagasin, DateAchat, URLTicket
FROM VENTES_EXT;

ALTER TABLE VENTES ADD CONSTRAINT pk_ventes PRIMARY KEY (IdVente);
ALTER TABLE VENTES ADD CONSTRAINT fk_ventes_clients FOREIGN KEY (IdClient) REFERENCES CLIENTS(IdClient);
ALTER TABLE VENTES ADD CONSTRAINT fk_ventes_magasins FOREIGN KEY (IdMagasin) REFERENCES MAGASINS(IdMagasin);




--------------------------------------------------------------------------------------
-- Décomposition des articles (code exemple avec limite) 
CREATE VIEW ARTICLES_DECOMPOSE AS
SELECT IdVente, 
       REGEXP_SUBSTR(str, '[^.]+', 1, 1) as IdArticle,
       REGEXP_SUBSTR(str, '[^.]+', 1, 2) as Libelle,
       REGEXP_SUBSTR(str, '[^.]+', 1, 3) as Prix,
       REGEXP_SUBSTR(str, '[^.]+', 1, 4) as Quantite,
       REGEXP_SUBSTR(str, '[^.]+', 1, 5) as Console
FROM
(
    SELECT DISTINCT IdVente, TRIM(REGEXP_SUBSTR(str, '[^&]+', 1, LEVEL)) str
    FROM (SELECT IdVente, ListeAchats str FROM VENTES_EXT) t
    CONNECT BY INSTR(str, '&', 1, LEVEL - 1) > 0
    AND PRIOR IdVente = IdVente --(limite la boucle)
    AND PRIOR SYS_GUID() IS NOT NULL
    ORDER BY IdVente
);




--------------------------------------------------------------------------------------
-- Table ARTICLES

CREATE TABLE ARTICLES (
    IdArticle NUMBER,
    LibelleArticle VARCHAR2(200),
    Console VARCHAR2(50)
);

ALTER TABLE ARTICLES ADD CONSTRAINT pk_articles PRIMARY KEY (IdArticle, Console);


INSERT INTO ARTICLES (IdArticle, LibelleArticle, Console)
SELECT DISTINCT 
    IdArticle,
    Libelle,
    Console
FROM ARTICLES_DECOMPOSE
WHERE IdArticle IS NOT NULL;




--------------------------------------------------------------------------------------
-- Table LIGNES_VENTES


CREATE TABLE LIGNES_VENTES (
    IdLigneVente NUMBER PRIMARY KEY,
    IdVente NUMBER,
    IdArticle NUMBER,
    Console VARCHAR2(50),
    Prix NUMBER(10,2),
    Quantite NUMBER
);

ALTER TABLE LIGNES_VENTES ADD CONSTRAINT fk_lignes_ventes FOREIGN KEY (IdVente) REFERENCES VENTES(IdVente);
ALTER TABLE LIGNES_VENTES ADD CONSTRAINT fk_lignes_articles FOREIGN KEY (IdArticle, Console) REFERENCES ARTICLES(IdArticle, Console);

INSERT INTO LIGNES_VENTES (IdLigneVente, IdVente, IdArticle, Console, Prix, Quantite)
SELECT 
    ROWNUM,
    TO_NUMBER(IdVente),
    TO_NUMBER(IdArticle),
    Console,
    Prix,
    TO_NUMBER(Quantite)
FROM ARTICLES_DECOMPOSE
WHERE IdArticle IS NOT NULL;




--------------------------------------------------------------------------------------
-- Tests
/*SELECT * FROM CLIENTS;
SELECT * FROM MAGASINS;
SELECT * FROM VENTES;
SELECT * FROM ARTICLES_DECOMPOSE;
SELECT * FROM ARTICLES;
SELECT * FROM LIGNES_VENTES;
*/



