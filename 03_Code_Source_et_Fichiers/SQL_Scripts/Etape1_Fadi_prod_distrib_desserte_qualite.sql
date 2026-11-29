/* ============================================================================
   MISE À JOUR ÉTAPE 1 — FADI (Alignement sur les 7 fichiers Excel réels)
   À exécuter dans SSMS sur localhost (relançable 100%).
   ============================================================================ */
USE SA_SONEDE;
GO

-- 1. Ajout de Mois et Territoire sur Stg_Distribution (pour fichiers mensuel national + mensuel par gouvernorat/district)
IF COL_LENGTH(N'dbo.Stg_Distribution', N'Mois') IS NULL
    ALTER TABLE dbo.Stg_Distribution ADD Mois NVARCHAR(30) NULL;
IF COL_LENGTH(N'dbo.Stg_Distribution', N'Territoire') IS NULL
    ALTER TABLE dbo.Stg_Distribution ADD Territoire NVARCHAR(100) NULL;
GO

-- 2. Ajout de Operateur et Effectif_Population_1000 sur Stg_Desserte
IF COL_LENGTH(N'dbo.Stg_Desserte', N'Operateur') IS NULL
    ALTER TABLE dbo.Stg_Desserte ADD Operateur NVARCHAR(50) NULL;
IF COL_LENGTH(N'dbo.Stg_Desserte', N'Effectif_Population_1000') IS NULL
    ALTER TABLE dbo.Stg_Desserte ADD Effectif_Population_1000 NVARCHAR(50) NULL;
GO

-- 3. Ajout de Gouvernorat sur Stg_Taux_Branchement_Menages
IF COL_LENGTH(N'dbo.Stg_Taux_Branchement_Menages', N'Gouvernorat') IS NULL
    ALTER TABLE dbo.Stg_Taux_Branchement_Menages ADD Gouvernorat NVARCHAR(100) NULL;
GO

/* ============================================================================
   MISE À JOUR ÉTAPE 1 — FADI (Partie Staging uniquement - Règle R9)
   À exécuter dans SSMS sur localhost (relançable 100%).
   ============================================================================ */
USE SA_SONEDE;
GO

-- 1. Ajout de Mois et Territoire sur Stg_Distribution
IF COL_LENGTH(N'dbo.Stg_Distribution', N'Mois') IS NULL
    ALTER TABLE dbo.Stg_Distribution ADD Mois NVARCHAR(30) NULL;
IF COL_LENGTH(N'dbo.Stg_Distribution', N'Territoire') IS NULL
    ALTER TABLE dbo.Stg_Distribution ADD Territoire NVARCHAR(100) NULL;
GO

-- 2. Ajout de Operateur et Effectif_Population_1000 sur Stg_Desserte
IF COL_LENGTH(N'dbo.Stg_Desserte', N'Operateur') IS NULL
    ALTER TABLE dbo.Stg_Desserte ADD Operateur NVARCHAR(50) NULL;
IF COL_LENGTH(N'dbo.Stg_Desserte', N'Effectif_Population_1000') IS NULL
    ALTER TABLE dbo.Stg_Desserte ADD Effectif_Population_1000 NVARCHAR(50) NULL;
GO

-- 3. Ajout de Gouvernorat sur Stg_Taux_Branchement_Menages
IF COL_LENGTH(N'dbo.Stg_Taux_Branchement_Menages', N'Gouvernorat') IS NULL
    ALTER TABLE dbo.Stg_Taux_Branchement_Menages ADD Gouvernorat NVARCHAR(100) NULL;
GO


SELECT 'Mise à jour Fadi OK' AS Statut;
GO