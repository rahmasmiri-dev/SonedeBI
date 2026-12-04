/* =====================================================================
   PHASE 3 - ÉTAPE 5 (préparation) : vue typée de MELAK pour Fact_Climat_Demo (D7)
   Sources : Stg_Climat     (Open-Meteo ERA5, mensuel par gouvernorat, 2007-2024)
             Stg_Population (INS, population et ménages par gouvernorat, en milliers)
   Grain de la vue : mois x gouvernorat (5 184 lignes attendues = 24 x 216 mois).
   La population et les ménages sont annuels : la valeur de l'année est répétée
   sur ses 12 mois. Les années sans publication INS (2007-2013, 2015-2020)
   restent à NULL : aucune valeur n'est inventée ni interpolée.
   À exécuter APRÈS Etape1_Melak_climat_population.sql et les packages
   STG_Melak_Climat et STG_Melak_Population.
   Auteur : Melak. Relançable (CREATE OR ALTER). Ne modifie aucune table.
   ===================================================================== */
USE SA_SONEDE;
GO

/* ---------------------------------------------------------------------
   1. Vue climat + démographie par gouvernorat et par mois
      - Valeur INS : texte en milliers avec virgule ("1080,2") -> x 1000
      - "--" (sans objet) -> NULL
      - Date_Key = AAAAMM01 (Dim_Temps mensuel)
   --------------------------------------------------------------------- */
CREATE OR ALTER VIEW dbo.vw_Climat_Demo_Gouvernorat AS
WITH ref AS (
    SELECT Gouvernorat_Std, MAX(Code_ISO) AS Code_ISO
    FROM dbo.Stg_Ref_Gouvernorat
    WHERE Code_ISO IS NOT NULL
    GROUP BY Gouvernorat_Std
),
noms AS (
    SELECT DISTINCT Nom_Brut, Gouvernorat_Std
    FROM dbo.Stg_Ref_Gouvernorat
),
pop AS (
    SELECT n.Gouvernorat_Std,
           TRY_CAST(p.Annee AS SMALLINT) AS Annee,
           MAX(CASE WHEN p.Indicateur = N'Population' THEN v.Nb END) AS Population,
           MAX(CASE WHEN p.Indicateur = N'Menages'    THEN v.Nb END) AS Nb_Menages
    FROM dbo.Stg_Population p
    JOIN noms n ON n.Nom_Brut = p.Gouvernorat
    CROSS APPLY (SELECT CAST(ROUND(TRY_CAST(REPLACE(p.Valeur, N',', N'.') AS DECIMAL(12,1))
                                   * 1000, 0) AS BIGINT) AS Nb) v
    WHERE p.Source_File = N'population-menages-par-gouvernorat-INS-2023.xlsx'
    GROUP BY n.Gouvernorat_Std, TRY_CAST(p.Annee AS SMALLINT)
)
SELECT TRY_CAST(c.Annee AS INT) * 10000 + TRY_CAST(c.Mois AS INT) * 100 + 1 AS Date_Key,
       r.Code_ISO                                                     AS Code_ISO,
       c.Gouvernorat                                                  AS Gouvernorat_Std,
       TRY_CAST(c.Annee AS SMALLINT)                                  AS Annee,
       TRY_CAST(c.Mois AS TINYINT)                                    AS Mois,
       TRY_CAST(REPLACE(c.Pluviometrie_mm, N',', N'.') AS DECIMAL(18,3)) AS Pluviometrie_mm,
       TRY_CAST(REPLACE(c.Temp_Moy_C, N',', N'.') AS DECIMAL(18,3))      AS Temp_Moy_C,
       pop.Population,
       pop.Nb_Menages
FROM dbo.Stg_Climat c
LEFT JOIN ref r   ON r.Gouvernorat_Std = c.Gouvernorat
LEFT JOIN pop     ON pop.Gouvernorat_Std = c.Gouvernorat
                 AND pop.Annee = TRY_CAST(c.Annee AS SMALLINT)
WHERE c.Source_File = N'climat-openmeteo-gouvernorats-2007-2024.csv';
GO

/* ---------------------------------------------------------------------
   2. Contrôles - résultats attendus entre parenthèses
   --------------------------------------------------------------------- */
SELECT 'Lignes de la vue (5184)' AS Controle, COUNT(*) AS Resultat
FROM dbo.vw_Climat_Demo_Gouvernorat
UNION ALL
SELECT 'Gouvernorats distincts (24)', COUNT(DISTINCT Code_ISO)
FROM dbo.vw_Climat_Demo_Gouvernorat
UNION ALL
SELECT 'Lignes sans code ISO (0)', COUNT(*)
FROM dbo.vw_Climat_Demo_Gouvernorat WHERE Code_ISO IS NULL
UNION ALL
SELECT 'Mesures climat non convertibles (0)', COUNT(*)
FROM dbo.vw_Climat_Demo_Gouvernorat
WHERE Date_Key IS NULL OR Pluviometrie_mm IS NULL OR Temp_Moy_C IS NULL
UNION ALL
SELECT 'Libellés INS sans gouvernorat (0)', COUNT(*)
FROM dbo.Stg_Population p
WHERE p.Source_File = N'population-menages-par-gouvernorat-INS-2023.xlsx'
  AND NOT EXISTS (SELECT 1 FROM dbo.Stg_Ref_Gouvernorat g WHERE g.Nom_Brut = p.Gouvernorat)
UNION ALL
SELECT 'Mois avec population (1440 = 24 x 12 x 5 ans)', COUNT(*)
FROM dbo.vw_Climat_Demo_Gouvernorat WHERE Population IS NOT NULL
UNION ALL
SELECT 'Population 2023, janvier (11887500)', SUM(Population)
FROM dbo.vw_Climat_Demo_Gouvernorat WHERE Date_Key = 20230101
UNION ALL
SELECT 'Ménages 2023, janvier (3198900)', SUM(Nb_Menages)
FROM dbo.vw_Climat_Demo_Gouvernorat WHERE Date_Key = 20230101;
GO
-- Note : la somme des 24 gouvernorats diffère du TOTAL imprimé par l'INS
-- de quelques centaines (arrondis de la publication : 11 887,4 milliers).
