/* =====================================================================
   PHASE 3 - ÉTAPE 1 : sources complémentaires de MELAK (décision D7)
   Fichiers : climat-openmeteo-gouvernorats-2007-2024.csv (Open-Meteo, ERA5)
              population-menages-par-gouvernorat-INS-2023.xlsx (INS)
   À exécuter APRÈS SONEDE_SQL_Scripts.sql et Etape1_Melak_abonnes_branchements.sql.
   Auteur : Melak. Relançable. Ne modifie que Stg_Climat, Stg_Population,
   Stg_Ref_Point_Climat, et ajoute 5 variantes dans Stg_Ref_Gouvernorat.
   ===================================================================== */
USE SA_SONEDE;
GO

/* ---------------------------------------------------------------------
   1. Stg_Climat : structure du script du groupe conservée
      (une ligne par gouvernorat x année x mois, agrégée par SSIS)
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.Stg_Climat', N'U') IS NULL
CREATE TABLE dbo.Stg_Climat (
    Gouvernorat     NVARCHAR(100),
    Annee           NVARCHAR(10),
    Mois            NVARCHAR(10),
    Pluviometrie_mm NVARCHAR(30),
    Temp_Moy_C      NVARCHAR(30),
    Source_File     NVARCHAR(200),
    Load_Date       DATETIME2 DEFAULT SYSDATETIME()
);
GO

/* ---------------------------------------------------------------------
   2. Référentiel des 24 points climatiques (chefs-lieux) : location_id
      du fichier Open-Meteo -> gouvernorat. Préfixe Stg_Ref_ : jamais vidé.
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.Stg_Ref_Point_Climat', N'U') IS NULL
CREATE TABLE dbo.Stg_Ref_Point_Climat (
    Location_Id     INT           NOT NULL PRIMARY KEY,
    Gouvernorat_Std NVARCHAR(100) NOT NULL,
    Latitude        DECIMAL(9,6)  NOT NULL,
    Longitude       DECIMAL(9,6)  NOT NULL
);
GO

INSERT INTO dbo.Stg_Ref_Point_Climat (Location_Id, Gouvernorat_Std, Latitude, Longitude)
SELECT v.Location_Id, v.Gouvernorat_Std, v.Latitude, v.Longitude
FROM (VALUES
    ( 0, N'Tunis',       36.8065, 10.1815), ( 1, N'Ariana',      36.8625, 10.1956),
    ( 2, N'Ben Arous',   36.7531, 10.2189), ( 3, N'La Manouba',  36.8101, 10.0956),
    ( 4, N'Nabeul',      36.4561, 10.7376), ( 5, N'Zaghouan',    36.4029, 10.1429),
    ( 6, N'Bizerte',     37.2744,  9.8739), ( 7, N'Béja',        36.7256,  9.1817),
    ( 8, N'Jendouba',    36.5011,  8.7802), ( 9, N'Le Kef',      36.1826,  8.7149),
    (10, N'Siliana',     36.0849,  9.3708), (11, N'Kairouan',    35.6781, 10.0963),
    (12, N'Kasserine',   35.1676,  8.8365), (13, N'Sidi Bouzid', 35.0382,  9.4849),
    (14, N'Sousse',      35.8256, 10.6084), (15, N'Monastir',    35.7643, 10.8113),
    (16, N'Mahdia',      35.5047, 11.0622), (17, N'Sfax',        34.7406, 10.7603),
    (18, N'Gafsa',       34.4250,  8.7842), (19, N'Tozeur',      33.9197,  8.1335),
    (20, N'Kébili',      33.7044,  8.9690), (21, N'Gabès',       33.8815, 10.0982),
    (22, N'Médenine',    33.3549, 10.5055), (23, N'Tataouine',   32.9297, 10.4518)
) v(Location_Id, Gouvernorat_Std, Latitude, Longitude)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Stg_Ref_Point_Climat r
                  WHERE r.Location_Id = v.Location_Id);
GO

/* ---------------------------------------------------------------------
   3. Stg_Population en format long (le script du groupe prévoyait
      Population et Nb_Menages côte à côte ; les tableaux INS sont deux
      tableaux séparés, en colonnes par année).
      Une ligne par gouvernorat x année x indicateur (Population / Menages).
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.Stg_Population', N'U') IS NOT NULL
   AND COL_LENGTH(N'dbo.Stg_Population', N'Indicateur') IS NULL
    DROP TABLE dbo.Stg_Population;      -- ancienne version, vide
GO
IF OBJECT_ID(N'dbo.Stg_Population', N'U') IS NULL
CREATE TABLE dbo.Stg_Population (
    Gouvernorat NVARCHAR(100),
    Annee       NVARCHAR(20),
    Indicateur  NVARCHAR(20),          -- 'Population' ou 'Menages'
    Valeur      NVARCHAR(30),          -- milliers, virgule décimale (source)
    Source_File NVARCHAR(200),
    Load_Date   DATETIME2 DEFAULT SYSDATETIME()
);
GO

/* ---------------------------------------------------------------------
   4. Variantes de noms de l'INS (sans accent) dans le référentiel
      partagé, règle 3.3 du guide. La casse est déjà ignorée par le
      classement de la base (Le kef = Le Kef).
   --------------------------------------------------------------------- */
INSERT INTO dbo.Stg_Ref_Gouvernorat (Nom_Brut, Gouvernorat_Std, Zone, Code_ISO)
SELECT v.Nom_Brut, v.Gouvernorat_Std, v.Zone, v.Code_ISO
FROM (VALUES
    (N'Beja',     N'Béja',       N'Nord-Ouest', N'TN-31'),
    (N'Gabes',    N'Gabès',      N'Sud-Est',    N'TN-81'),
    (N'Medenine', N'Médenine',   N'Sud-Est',    N'TN-82'),
    (N'Kebili',   N'Kébili',     N'Sud-Ouest',  N'TN-73'),
    (N'Manouba',  N'La Manouba', N'Grand Tunis', N'TN-14')
) v(Nom_Brut, Gouvernorat_Std, Zone, Code_ISO)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Stg_Ref_Gouvernorat r
                  WHERE r.Nom_Brut = v.Nom_Brut);
GO

/* ---------------------------------------------------------------------
   5. Vérification - attendu : 1 / 24 / 1 / 24 / 0
   --------------------------------------------------------------------- */
SELECT
    CASE WHEN OBJECT_ID(N'dbo.Stg_Climat', N'U') IS NOT NULL THEN 1 ELSE 0 END AS stg_climat_ok,
    (SELECT COUNT(*) FROM dbo.Stg_Ref_Point_Climat)                           AS points_24,
    CASE WHEN COL_LENGTH(N'dbo.Stg_Population', N'Indicateur') IS NOT NULL
         THEN 1 ELSE 0 END                                                    AS stg_population_ok,
    (SELECT COUNT(DISTINCT Gouvernorat_Std) FROM dbo.Stg_Ref_Gouvernorat)     AS gouvernorats_24,
    (SELECT COUNT(*) FROM dbo.Stg_Ref_Point_Climat p
     WHERE NOT EXISTS (SELECT 1 FROM dbo.Stg_Ref_Gouvernorat g
                       WHERE g.Gouvernorat_Std = p.Gouvernorat_Std))          AS points_sans_gouvernorat_0;
GO
