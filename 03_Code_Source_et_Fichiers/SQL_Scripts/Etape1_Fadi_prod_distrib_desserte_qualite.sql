USE SA_SONEDE;
GO
IF OBJECT_ID(N'dbo.Stg_Fadi_Distribution_Mensuelle',N'U') IS NULL CREATE TABLE dbo.Stg_Fadi_Distribution_Mensuelle (Id INT IDENTITY(1,1) PRIMARY KEY, Annee INT NULL, Mois NVARCHAR(30) NULL, Territoire NVARCHAR(100) NULL, Volume_1000m3 NVARCHAR(50) NULL, Source_File NVARCHAR(255) NULL, Date_Chargement DATETIME DEFAULT GETDATE());
GO
IF OBJECT_ID(N'dbo.Stg_Fadi_Taux_Branchement_Gouv',N'U') IS NULL CREATE TABLE dbo.Stg_Fadi_Taux_Branchement_Gouv (Id INT IDENTITY(1,1) PRIMARY KEY, Annee INT NULL, Gouvernorat NVARCHAR(100) NULL, Milieu NVARCHAR(50) NULL, Effectif_Menages_1000 NVARCHAR(50) NULL, Menages_Branches_1000 NVARCHAR(50) NULL, Taux_Branchement NVARCHAR(50) NULL, Source_File NVARCHAR(255) NULL, Date_Chargement DATETIME DEFAULT GETDATE());
GO
IF OBJECT_ID(N'dbo.Stg_Fadi_Desserte',N'U') IS NULL CREATE TABLE dbo.Stg_Fadi_Desserte (Id INT IDENTITY(1,1) PRIMARY KEY, Annee INT NULL, Milieu NVARCHAR(50) NULL, Operateur NVARCHAR(50) NULL, Effectif_Population_1000 NVARCHAR(50) NULL, Population_Desservie_1000 NVARCHAR(50) NULL, Source_File NVARCHAR(255) NULL, Date_Chargement DATETIME DEFAULT GETDATE());
GO
SELECT N'Etape 1 Fadi Staging OK' AS Statut;