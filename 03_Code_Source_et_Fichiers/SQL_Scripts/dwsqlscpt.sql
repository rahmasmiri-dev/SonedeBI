--1. MISE A JOUR TABLES STAGING (SA_SONEDE)
-- ============================================================
USE SA_SONEDE;
GO

IF OBJECT_ID('dbo.Stg_Fadi_Distribution_Mensuelle', 'U') IS NOT NULL
    DROP TABLE dbo.Stg_Fadi_Distribution_Mensuelle;
CREATE TABLE dbo.Stg_Fadi_Distribution_Mensuelle (
    Annee NVARCHAR(50),
    Mois NVARCHAR(50),
    Territoire NVARCHAR(150),
    Operateur NVARCHAR(100),
    Volume_Distribue_1000m3 NVARCHAR(100)
);
GO

IF OBJECT_ID('dbo.Stg_Fadi_Desserte', 'U') IS NOT NULL
    DROP TABLE dbo.Stg_Fadi_Desserte;
CREATE TABLE dbo.Stg_Fadi_Desserte (
    Gouvernorat NVARCHAR(150),
    Milieu NVARCHAR(100),
    Effectif_Population_1000 NVARCHAR(100),
    Population_Desservie_1000 NVARCHAR(100),
    Taux_Desserte_Pct NVARCHAR(100)
);
GO

IF OBJECT_ID('dbo.Stg_Fadi_Taux_Branchement_Gouv', 'U') IS NOT NULL
    DROP TABLE dbo.Stg_Fadi_Taux_Branchement_Gouv;
CREATE TABLE dbo.Stg_Fadi_Taux_Branchement_Gouv (
    Annee NVARCHAR(50),
    Gouvernorat NVARCHAR(150),
    Milieu NVARCHAR(100),
    Effectif_Menages_1000 NVARCHAR(100),
    Menages_Branches_1000 NVARCHAR(100),
    Taux_Branchement_Pct NVARCHAR(100)
);
GO

-- ============================================================
-- 2. MISE A JOUR TABLES FAITS (SONEDE_DW)
-- ============================================================
USE SONEDE_DW;
GO

IF OBJECT_ID('dbo.Fact_Desserte', 'U') IS NOT NULL
    DROP TABLE dbo.Fact_Desserte;
CREATE TABLE dbo.Fact_Desserte (
    Fact_ID INT IDENTITY(1,1) PRIMARY KEY,
    Temps_SK INT NOT NULL,
    Territoire_SK INT NOT NULL,
    Milieu_SK INT NOT NULL,
    Effectif_Population_1000 FLOAT NULL,
    Population_Desservie_1000 FLOAT NULL,
    Taux_Desserte_Pct FLOAT NULL
);
GO

IF OBJECT_ID('dbo.Fact_Taux_Branchement', 'U') IS NOT NULL
    DROP TABLE dbo.Fact_Taux_Branchement;
CREATE TABLE dbo.Fact_Taux_Branchement (
    Fact_ID INT IDENTITY(1,1) PRIMARY KEY,
    Temps_SK INT NOT NULL,
    Territoire_SK INT NOT NULL,
    Milieu_SK INT NOT NULL,
    Effectif_Menages_1000 FLOAT NULL,
    Menages_Branches_1000 FLOAT NULL,
    Taux_Branchement_Pct FLOAT NULL
);
