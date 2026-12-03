/* ============================================================================
   Projet BI SONEDE - Phase 3 (Livrable Rihab)
   Fichier : 03_Code_Source_et_Fichiers/SQL_Scripts/Etape5_Rihab_vues_DW.sql
   Objet   : Création des 4 vues typées dans SA_SONEDE pour l'alimentation DW
             (Données nationales -> membre TN / ENSEMBLE de Dim_Territoire)
   ============================================================================ */

USE SA_SONEDE;
GO

-- 1. Vue Branchements Global (pour Melak - Fact_Branchement)
CREATE OR ALTER VIEW dbo.vw_Rihab_Branchements_Global
AS
SELECT
    TRY_CAST(LTRIM(RTRIM(Annee)) AS INT) AS Annee,
    LTRIM(RTRIM(Type_Realisation)) AS Type_Realisation,
    TRY_CAST(REPLACE(LTRIM(RTRIM(Nb_Branchements)), ' ', '') AS INT) AS Nb_Branchements,
    'TN' AS Code_Territoire
FROM dbo.Stg_Branchements_Global
WHERE TRY_CAST(LTRIM(RTRIM(Annee)) AS INT) IS NOT NULL;
GO

-- 2. Vue Consommation par Secteur (pour Wael - Fact_Consommation)
CREATE OR ALTER VIEW dbo.vw_Rihab_Conso_Secteur
AS
SELECT
    TRY_CAST(LTRIM(RTRIM(Annee)) AS INT) AS Annee,
    LTRIM(RTRIM(Secteur)) AS Secteur,
    TRY_CAST(REPLACE(REPLACE(LTRIM(RTRIM(Volume_1000m3)), ' ', ''), ',', '.') AS DECIMAL(18, 3)) AS Volume_1000m3,
    'TN' AS Code_Territoire
FROM dbo.Stg_Conso_Secteur
WHERE TRY_CAST(LTRIM(RTRIM(Annee)) AS INT) IS NOT NULL;
GO

-- 3. Vue Abonnés par Trimestre (pour Wael)
-- Date_Key = 1er jour du 1er mois du trimestre (AAAA0101, AAAA0401, AAAA0701, AAAA1001)
CREATE OR ALTER VIEW dbo.vw_Rihab_Abonnes_Trimestre
AS
SELECT
    TRY_CAST(LTRIM(RTRIM(Annee)) AS INT) AS Annee,
    TRY_CAST(LTRIM(RTRIM(Trimestre)) AS INT) AS Trimestre,
    (TRY_CAST(LTRIM(RTRIM(Annee)) AS INT) * 10000)
        + (((TRY_CAST(LTRIM(RTRIM(Trimestre)) AS INT) - 1) * 3 + 1) * 100)
        + 1 AS Date_Key,
    LTRIM(RTRIM(Usage_)) AS Usage,
    TRY_CAST(REPLACE(LTRIM(RTRIM(Nb_Abonnes)), ' ', '') AS INT) AS Nb_Abonnes,
    'TN' AS Code_Territoire
FROM dbo.Stg_Abonnes_Trimestre
WHERE TRY_CAST(LTRIM(RTRIM(Annee)) AS INT) IS NOT NULL
  AND TRY_CAST(LTRIM(RTRIM(Trimestre)) AS INT) BETWEEN 1 AND 4;
GO

-- 4. Vue Taux de Branchement (pour Fadi - Fact_Taux_Branchement)
CREATE OR ALTER VIEW dbo.vw_Rihab_Taux_Branchement
AS
SELECT
    TRY_CAST(LTRIM(RTRIM(Annee)) AS INT) AS Annee,
    LTRIM(RTRIM(Milieu)) AS Milieu,
    TRY_CAST(REPLACE(REPLACE(LTRIM(RTRIM(Taux_Branchement)), ' ', ''), ',', '.') AS DECIMAL(10, 6)) AS Taux_Branchement,
    'TN' AS Code_Territoire
FROM dbo.Stg_Taux_Branchement_Menages
WHERE TRY_CAST(LTRIM(RTRIM(Annee)) AS INT) IS NOT NULL
  AND TRY_CAST(REPLACE(REPLACE(LTRIM(RTRIM(Taux_Branchement)), ' ', ''), ',', '.') AS DECIMAL(10, 6)) IS NOT NULL
  AND Source_File = N'evolution-du-taux-de-branchement-global-des-menages.xlsx';
GO