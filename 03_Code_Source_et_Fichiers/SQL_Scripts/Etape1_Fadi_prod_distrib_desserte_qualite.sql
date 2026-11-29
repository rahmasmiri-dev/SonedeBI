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

USE SONEDE_DW;
GO

-- 4. Peuplement des 7 pôles réels dans Dim_Source_Eau
MERGE dbo.Dim_Source_Eau AS T
USING (VALUES
    (N'Bizerte',                        N'Pôle de production'),
    (N'Nord Ouest',                     N'Pôle de production'),
    (N'Zaghouan',                       N'Pôle de production'),
    (N'Complexe Ghedir Golla',          N'Pôle de production'),
    (N'Eaux du Nord & Complexe Belli',  N'Pôle de production'),
    (N'Gabès',                          N'Pôle de production'),
    (N'Sud Tunisien',                   N'Pôle de production')
) AS S(Source_Libelle, Type_Ressource)
ON T.Source_Libelle = S.Source_Libelle
WHEN NOT MATCHED THEN
    INSERT (Source_Libelle, Type_Ressource) VALUES (S.Source_Libelle, S.Type_Ressource);
GO

-- 5. Peuplement des milieux réels (Communal / Non Communal / Ensemble) dans Dim_Milieu
MERGE dbo.Dim_Milieu AS T
USING (VALUES (N'Communal'), (N'Non Communal'), (N'Ensemble')) AS S(Milieu)
ON T.Milieu = S.Milieu
WHEN NOT MATCHED THEN
    INSERT (Milieu) VALUES (S.Milieu);
GO

-- 6. Ajout des colonnes analytiques sur Fact_Distribution, Fact_Desserte et Fact_Taux_Branchement
IF COL_LENGTH(N'dbo.Fact_Distribution', N'Territoire_SK') IS NULL
    ALTER TABLE dbo.Fact_Distribution ADD Territoire_SK INT NULL REFERENCES dbo.Dim_Territoire(Territoire_SK);

IF COL_LENGTH(N'dbo.Fact_Desserte', N'Operateur') IS NULL
    ALTER TABLE dbo.Fact_Desserte ADD Operateur NVARCHAR(50) NULL;
IF COL_LENGTH(N'dbo.Fact_Desserte', N'Effectif_Population_1000') IS NULL
    ALTER TABLE dbo.Fact_Desserte ADD Effectif_Population_1000 DECIMAL(12,3) NULL;

IF COL_LENGTH(N'dbo.Fact_Taux_Branchement', N'Territoire_SK') IS NULL
    ALTER TABLE dbo.Fact_Taux_Branchement ADD Territoire_SK INT NULL REFERENCES dbo.Dim_Territoire(Territoire_SK);
GO

SELECT 'Mise à jour Fadi OK' AS Statut;
GO