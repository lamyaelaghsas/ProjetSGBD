-------------------------------------------
--DROP PROCEDURE MAJ_STATS;
--DROP TABLE STATS_LOG;
--BEGIN
--    dbms_scheduler.drop_job(
--    job_name => 'JOB_STATS',
--    force => true
--    );
--END;
-------------------------------------------




--------------------------------------------------------------------------------------
-- Dans ENTREPOT, créer la table log si elle n'existe pas déjà
CREATE TABLE STATS_LOG (
    IdLog NUMBER PRIMARY KEY,
    DateLog DATE,
    TotalVentes NUMBER
);




--------------------------------------------------------------------------------------
-- Dans GAMES_USER
-- DBLink vers ENTREPOT
CREATE DATABASE LINK LINK_ENTREPOT
CONNECT TO ENTREPOT IDENTIFIED BY oracle
USING '(DESCRIPTION=(ADDRESS=(PROTOCOL=TCP)(HOST=192.168.0.55)(PORT=1521))(CONNECT_DATA=(SERVICE_NAME=orcl)))';

--SELECT * FROM DUAL@LINK_ENTREPOT;




--------------------------------------------------------------------------------------
-- Dans GAMES_USER
-- Création d'une procédure stockée
CREATE OR REPLACE PROCEDURE MAJ_STATS IS
    totalBD1 NUMBER;
    totalBD2 NUMBER;
    totalGlobal NUMBER;
BEGIN
    -- Compter ventes BD1 + BD2
    SELECT COUNT(*) INTO totalBD1 FROM VENTES;
    SELECT COUNT(*) INTO totalBD2 FROM VENTES@LINK_BD2;
    totalGlobal := totalBD1 + totalBD2;
    
    -- Insérer dans ENTREPOT via DBLink
    INSERT INTO STATS_LOG@LINK_ENTREPOT VALUES(
        (SELECT COALESCE(MAX(IdLog)+1, 1) FROM STATS_LOG@LINK_ENTREPOT),
        SYSDATE,
        totalGlobal
    );
    COMMIT;
END MAJ_STATS;




--------------------------------------------------------------------------------------
-- Dans GAMES_USER
-- Création du job qui exécutera la procédure
BEGIN
    DBMS_SCHEDULER.CREATE_JOB(
        job_name => 'JOB_STATS',
        job_type => 'STORED_PROCEDURE',
        job_action => 'MAJ_STATS',
        repeat_interval => 'FREQ=DAILY; BYHOUR=3; BYMINUTE=0',
        enabled => TRUE
    );
END;





--------------------------------------------------------------------------------------
-- Dans GAMES_USER

--Forcer l'exécution du job
BEGIN 
    DBMS_SCHEDULER.RUN_JOB('JOB_STATS'); 
END;


--Vérifier que le job existe bien
--select * from user_scheduler_jobs;


--Supprimer le job
--BEGIN
--    dbms_scheduler.drop_job(
--    job_name => 'JOB_STATS',
--    force => true
--    );
--END;




