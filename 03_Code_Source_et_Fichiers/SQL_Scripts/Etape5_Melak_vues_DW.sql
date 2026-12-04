/* =====================================================================
   PHASE 3 - ÉTAPE 5 (préparation) : vues typées de MELAK pour le DW
   Sources : Stg_Abonnes (abonnés par district, toutes années :
             Melak 2007-2011, Ahlem 2012-2017, Nour 2018-2019)
             Stg_Branchements (branchements 2020, fichier de Melak)
   À exécuter APRÈS SONEDE_SQL_Scripts.sql et Etape1_Melak_abonnes_branchements.sql.
   Auteur : Melak. Relançable (CREATE OR ALTER). Ne modifie aucune table.
   ===================================================================== */
USE SA_SONEDE;
GO

/* ---------------------------------------------------------------------
   1. Abonnés par district : mesures typées, district canonique,
      gouvernorat et code ISO. Source de Fact_Consommation (Nb_Abonnes).
   --------------------------------------------------------------------- */
CREATE OR ALTER VIEW dbo.vw_Abonnes_District AS
SELECT TRY_CAST(a.Annee AS SMALLINT)   AS Annee,
       a.District                      AS District_Brut,
       r.District_Std,
       r.Gouvernorat_Std,
       g.Code_ISO,
       a.Usage_,
       TRY_CAST(a.Nb_Abonnes AS INT)   AS Nb_Abonnes,
       a.Source_File
FROM dbo.Stg_Abonnes a
LEFT JOIN dbo.Stg_Ref_District r ON r.Nom_Brut = a.District
OUTER APPLY (SELECT TOP (1) x.Code_ISO
             FROM dbo.Stg_Ref_Gouvernorat x
             WHERE x.Gouvernorat_Std = r.Gouvernorat_Std
               AND x.Code_ISO IS NOT NULL) g
WHERE a.Source_File LIKE N'nombre-d-abonnes-par-usage-en-%';
GO

/* ---------------------------------------------------------------------
   2. Branchements 2020 par district. Source de Fact_Branchement.
   --------------------------------------------------------------------- */
CREATE OR ALTER VIEW dbo.vw_Branchements_District AS
SELECT TRY_CAST(b.Annee AS SMALLINT)   AS Annee,
       b.District                      AS District_Brut,
       r.District_Std,
       r.Gouvernorat_Std,
       g.Code_ISO,
       TRY_CAST(b.Nb_Entrep AS INT)    AS Nb_Entrep,
       TRY_CAST(b.Nb_Sonede AS INT)    AS Nb_Sonede,
       TRY_CAST(b.Nb_Total  AS INT)    AS Nb_Total,
       b.Source_File
FROM dbo.Stg_Branchements b
LEFT JOIN dbo.Stg_Ref_District r ON r.Nom_Brut = b.District
OUTER APPLY (SELECT TOP (1) x.Code_ISO
             FROM dbo.Stg_Ref_Gouvernorat x
             WHERE x.Gouvernorat_Std = r.Gouvernorat_Std
               AND x.Code_ISO IS NOT NULL) g
WHERE b.Source_File = N'nombre_branchement-_2020.xls';
GO

/* ---------------------------------------------------------------------
   3. Contrôles (rapport phase 2, section 3.11) - résultats attendus
   --------------------------------------------------------------------- */
-- 3.1 Rattachement au référentiel : attendu 0 / 0
SELECT 'Abonnes sans district canonique' AS Controle, COUNT(*) AS Resultat
FROM dbo.vw_Abonnes_District WHERE District_Std IS NULL OR Code_ISO IS NULL
UNION ALL
SELECT 'Branchements sans district canonique', COUNT(*)
FROM dbo.vw_Branchements_District WHERE District_Std IS NULL OR Code_ISO IS NULL
-- 3.2 Districts canoniques : attendu 38 / 38
UNION ALL
SELECT 'Districts abonnes 2007-2011', COUNT(DISTINCT District_Std)
FROM dbo.vw_Abonnes_District WHERE Annee BETWEEN 2007 AND 2011
UNION ALL
SELECT 'Districts branchements 2020', COUNT(DISTINCT District_Std)
FROM dbo.vw_Branchements_District
-- 3.3 Typage : attendu 0 / 0
UNION ALL
SELECT 'Abonnes non convertibles', COUNT(*)
FROM dbo.vw_Abonnes_District WHERE Annee IS NULL OR Nb_Abonnes IS NULL
UNION ALL
SELECT 'Branchements non convertibles', COUNT(*)
FROM dbo.vw_Branchements_District
WHERE Nb_Entrep IS NULL OR Nb_Sonede IS NULL OR Nb_Total IS NULL
-- 3.4 Cohérence du total des branchements : attendu 0
UNION ALL
SELECT 'Branchements Total <> Entrep + Sonede', COUNT(*)
FROM dbo.vw_Branchements_District WHERE Nb_Total <> Nb_Entrep + Nb_Sonede;
GO

-- 3.5 Valeurs suspectes R1 à R3 (rapport, 3.7) : attendu 7 lignes
WITH w AS (
    SELECT Annee, District_Std, Usage_, Nb_Abonnes AS v,
           LAG(Nb_Abonnes)  OVER (PARTITION BY District_Std, Usage_
                                  ORDER BY Annee) AS p,
           LEAD(Nb_Abonnes) OVER (PARTITION BY District_Std, Usage_
                                  ORDER BY Annee) AS s
    FROM dbo.vw_Abonnes_District
    WHERE Annee BETWEEN 2007 AND 2011
)
SELECT Annee, District_Std, Usage_, p, v, s,
       CASE WHEN v = 0 AND p > 0 AND s > 0 THEN 'R1'
            WHEN Usage_ = N'Domestique non branché'
                 AND p > 0 AND v - p >= 5 AND v - p >= 0.25 * p THEN 'R3'
            ELSE 'R2' END AS Regle
FROM w
WHERE (v = 0 AND p > 0 AND s > 0)                                 -- R1
   OR (p > 0 AND ABS(v - p) >= 5 AND ABS(v - p) >= 0.25 * p       -- R2
       AND s IS NOT NULL
       AND (v - s) * SIGN(v - p) >= 0.6 * ABS(v - p))
   OR (Usage_ = N'Domestique non branché'                         -- R3
       AND p > 0 AND v - p >= 5 AND v - p >= 0.25 * p)
ORDER BY Annee, District_Std;
GO
