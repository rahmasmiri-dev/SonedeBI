/* =====================================================================
   DW_Evolutions_Equipe.sql  -  décisions du groupe du 29/11/2026
   Seul script autorisé à modifier SONEDE_DW après le script commun
   (règle R9). Appliqué par une seule personne : Melak.
   Contenu : D1 (Dim_Territoire par district + membre national),
             D2 (Fact_Branchement), D5 (Fact_Taux_Branchement).
   Les nouvelles tables de D6 seront ajoutées ici quand leurs
   responsables auront envoyé leur structure.
   À exécuter APRÈS SONEDE_SQL_Scripts.sql. Relançable.
   ===================================================================== */
USE SONEDE_DW;
GO

/* ---------------------------------------------------------------------
   D1 - Dim_Territoire au niveau district
   - clé unique (Code_Gouvernorat, District) au lieu de Code_Gouvernorat
   - District obligatoire : 'TOUT LE GOUVERNORAT' pour une donnée par
     gouvernorat, 'ENSEMBLE' pour le membre national
   --------------------------------------------------------------------- */
UPDATE dbo.Dim_Territoire
SET District = 'NON RENSEIGNE'
WHERE Territoire_SK = 0 AND District IS NULL;

UPDATE dbo.Dim_Territoire            -- lignes éventuelles sans district
SET District = 'TOUT LE GOUVERNORAT'
WHERE District IS NULL;
GO

IF EXISTS (SELECT 1 FROM sys.key_constraints
           WHERE name = N'UQ_Dim_Territoire'
             AND parent_object_id = OBJECT_ID(N'dbo.Dim_Territoire'))
   AND NOT EXISTS (SELECT 1 FROM sys.index_columns ic
                   JOIN sys.key_constraints k
                     ON k.parent_object_id = ic.object_id
                    AND k.unique_index_id = ic.index_id
                   WHERE k.name = N'UQ_Dim_Territoire'
                     AND COL_NAME(ic.object_id, ic.column_id) = N'District')
    ALTER TABLE dbo.Dim_Territoire DROP CONSTRAINT UQ_Dim_Territoire;
GO

IF EXISTS (SELECT 1 FROM sys.columns
           WHERE object_id = OBJECT_ID(N'dbo.Dim_Territoire')
             AND name = N'District' AND is_nullable = 1)
    ALTER TABLE dbo.Dim_Territoire ALTER COLUMN District VARCHAR(100) NOT NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.key_constraints
               WHERE name = N'UQ_Dim_Territoire'
                 AND parent_object_id = OBJECT_ID(N'dbo.Dim_Territoire'))
    ALTER TABLE dbo.Dim_Territoire
        ADD CONSTRAINT UQ_Dim_Territoire UNIQUE (Code_Gouvernorat, District);
GO

-- Membre national (séries « Ensemble Tunisie », jamais additionnées
-- aux districts - règle R10)
IF NOT EXISTS (SELECT 1 FROM dbo.Dim_Territoire
               WHERE Code_Gouvernorat = 'TN' AND District = 'ENSEMBLE')
    INSERT INTO dbo.Dim_Territoire (Code_Gouvernorat, Gouvernorat, Zone, District)
    VALUES ('TN', 'Ensemble Tunisie', 'National', 'ENSEMBLE');
GO

/* ---------------------------------------------------------------------
   D2 - Fact_Branchement (grain : année x territoire)
   Sources : Melak (2020 par district), Wael (2019 par région),
             Rihab (branchements globaux, membre national)
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.Fact_Branchement', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Fact_Branchement (
        Fact_ID                BIGINT IDENTITY(1,1) PRIMARY KEY,
        Temps_SK               INT NOT NULL,
        Territoire_SK          INT NOT NULL,
        Nb_Branch_Entrepreneur INT NULL,
        Nb_Branch_Sonede       INT NULL,
        Nb_Branch_Total        INT NULL,
        CONSTRAINT FK_FBr_T FOREIGN KEY (Temps_SK)
            REFERENCES dbo.Dim_Temps(Temps_SK),
        CONSTRAINT FK_FBr_R FOREIGN KEY (Territoire_SK)
            REFERENCES dbo.Dim_Territoire(Territoire_SK),
        CONSTRAINT UQ_FBr UNIQUE (Temps_SK, Territoire_SK)
    );
    CREATE INDEX IX_FBr_Terr ON dbo.Fact_Branchement(Territoire_SK)
        INCLUDE (Nb_Branch_Total);
END;
GO

/* ---------------------------------------------------------------------
   D5 - Fact_Taux_Branchement (grain : année x territoire x milieu)
   Sources : Fadi (taux par gouvernorat), Rihab (taux global, membre
             national). Structure proposée par Fadi, avec le territoire.
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.Fact_Taux_Branchement', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Fact_Taux_Branchement (
        Fact_ID               BIGINT IDENTITY(1,1) PRIMARY KEY,
        Temps_SK              INT NOT NULL,
        Territoire_SK         INT NOT NULL,
        Milieu_SK             INT NOT NULL,
        Effectif_Menages_1000 DECIMAL(12,2) NULL,
        Menages_Branches_1000 DECIMAL(12,2) NULL,
        Taux_Branchement_Pct  DECIMAL(6,2)  NULL,
        CONSTRAINT FK_FTB_T FOREIGN KEY (Temps_SK)
            REFERENCES dbo.Dim_Temps(Temps_SK),
        CONSTRAINT FK_FTB_R FOREIGN KEY (Territoire_SK)
            REFERENCES dbo.Dim_Territoire(Territoire_SK),
        CONSTRAINT FK_FTB_M FOREIGN KEY (Milieu_SK)
            REFERENCES dbo.Dim_Milieu(Milieu_SK),
        CONSTRAINT UQ_FTB UNIQUE (Temps_SK, Territoire_SK, Milieu_SK)
    );
    CREATE INDEX IX_FTB_Terr ON dbo.Fact_Taux_Branchement(Territoire_SK);
END;
GO

/* ---------------------------------------------------------------------
   Vérification - attendu :
   2 / NOT NULL / 1 / 1 / 1
   --------------------------------------------------------------------- */
SELECT
    (SELECT COUNT(*) FROM sys.index_columns ic
     JOIN sys.key_constraints k ON k.parent_object_id = ic.object_id
                               AND k.unique_index_id = ic.index_id
     WHERE k.name = N'UQ_Dim_Territoire')                         AS uq_colonnes_2,
    (SELECT CASE WHEN is_nullable = 0 THEN 'NOT NULL' ELSE 'NULL' END
     FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.Dim_Territoire')
       AND name = N'District')                                    AS district,
    (SELECT COUNT(*) FROM dbo.Dim_Territoire
     WHERE Code_Gouvernorat = 'TN' AND District = 'ENSEMBLE')     AS membre_national_1,
    (SELECT COUNT(*) FROM sys.tables WHERE name = N'Fact_Branchement') AS fact_branchement_1,
    (SELECT COUNT(*) FROM sys.tables WHERE name = N'Fact_Taux_Branchement') AS fact_taux_branchement_1;
GO
