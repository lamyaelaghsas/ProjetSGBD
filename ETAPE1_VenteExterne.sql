-------------------------------------------
--DROP TABLE VENTES_EXT;
-------------------------------------------

-- Dans GAMES_USER



--------------------------------------------------------------------------------------
CREATE TABLE VENTES_EXT
(
    IdVente NUMBER,
    IdClient NUMBER,
    NomClient VARCHAR2(100),
    PrenomClient VARCHAR2(100),
    EmailClient VARCHAR2(200),
    IdMagasin NUMBER,
    NomMagasin VARCHAR2(100),
    CodePostalMagasin NUMBER,
    ListeAchats VARCHAR2(4000),
    DateAchat VARCHAR2(50),
    URLTicket VARCHAR2(500)
)
ORGANIZATION EXTERNAL
(
    TYPE ORACLE_LOADER
    DEFAULT DIRECTORY GAMES_DIR
    ACCESS PARAMETERS
    (
        --commentaires
        RECORDS DELIMITED BY NEWLINE
        CHARACTERSET AL32UTF8
        FIELDS TERMINATED BY ';'
        MISSING FIELD VALUES ARE NULL
        (
            IdVente,
            IdClient,
            NomClient CHAR(100),
            PrenomClient CHAR(100),
            EmailClient CHAR(200),
            IdMagasin,
            NomMagasin CHAR(100),
            CodePostalMagasin,
            ListeAchats CHAR(4000),
            DateAchat CHAR(50),
            URLTicket CHAR(500)
        )
    )
    LOCATION('ventes_games.txt')
)
REJECT LIMIT UNLIMITED;




--------------------------------------------------------------------------------------
-- test
--SELECT * FROM VENTES_EXT;








