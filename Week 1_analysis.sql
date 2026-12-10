-- =====================================================================
-- Week 1 | SQL analysis: 30-day readmission (Diabetes 130-US hospitals)
-- Dialect: SQLite (also valid in PostgreSQL unless noted)
-- Tables : encounters (diabetic_data.csv), admission_type,
--          admission_source, discharge_disposition
-- Target : readmitted '<30' = 1 ; '>30' or 'NO' = 0
-- Exclusions: discharge_disposition_id IN (11,13,14,19,20,21)
--             (expired / hospice - cannot be readmitted)
-- =====================================================================

-- ---------------------------------------------------------------------
-- 0. Analysis view: target + exclusions + derived groups
-- ---------------------------------------------------------------------
DROP VIEW IF EXISTS v_enc;
CREATE VIEW v_enc AS
SELECT
    e.*,
    CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END                AS target,
    CAST(time_in_hospital AS INTEGER)                              AS los,
    CASE
        WHEN CAST(time_in_hospital AS INTEGER) <= 2  THEN '1-2 days'
        WHEN CAST(time_in_hospital AS INTEGER) <= 4  THEN '3-4 days'
        WHEN CAST(time_in_hospital AS INTEGER) <= 7  THEN '5-7 days'
        ELSE '8-14 days'
    END                                                            AS los_band,
    -- ICD-9 grouping of primary diagnosis (Strack et al. 2014 style)
    CASE
        WHEN diag_1 = '?'                                  THEN 'Missing'
        WHEN diag_1 LIKE 'V%' OR diag_1 LIKE 'E%'          THEN 'Other'
        WHEN diag_1 LIKE '250%'                            THEN 'Diabetes'
        WHEN (CAST(diag_1 AS REAL) BETWEEN 390 AND 459) OR CAST(diag_1 AS REAL) = 785 THEN 'Circulatory'
        WHEN (CAST(diag_1 AS REAL) BETWEEN 460 AND 519) OR CAST(diag_1 AS REAL) = 786 THEN 'Respiratory'
        WHEN (CAST(diag_1 AS REAL) BETWEEN 520 AND 579) OR CAST(diag_1 AS REAL) = 787 THEN 'Digestive'
        WHEN CAST(diag_1 AS REAL) BETWEEN 800 AND 999      THEN 'Injury'
        WHEN CAST(diag_1 AS REAL) BETWEEN 710 AND 739      THEN 'Musculoskeletal'
        WHEN (CAST(diag_1 AS REAL) BETWEEN 580 AND 629) OR CAST(diag_1 AS REAL) = 788 THEN 'Genitourinary'
        WHEN CAST(diag_1 AS REAL) BETWEEN 140 AND 239      THEN 'Neoplasms'
        ELSE 'Other'
    END                                                            AS diag_group
FROM encounters e
WHERE discharge_disposition_id NOT IN ('11','13','14','19','20','21');

-- ---------------------------------------------------------------------
-- 1. Cohort size before / after exclusions
-- ---------------------------------------------------------------------
SELECT 'all encounters' AS cohort, COUNT(*) AS n, 
       ROUND(100.0*SUM(readmitted='<30')/COUNT(*),2) AS readm_30d_pct
FROM encounters
UNION ALL
SELECT 'excluded (expired/hospice)', COUNT(*), 
       ROUND(100.0*SUM(readmitted='<30')/COUNT(*),2)
FROM encounters
WHERE discharge_disposition_id IN ('11','13','14','19','20','21')
UNION ALL
SELECT 'analysis cohort', COUNT(*), ROUND(100.0*AVG(target),2) FROM v_enc;

-- ---------------------------------------------------------------------
-- 2. Target distribution (raw 3 classes and binary)
-- ---------------------------------------------------------------------
SELECT readmitted, COUNT(*) AS n,
       ROUND(100.0*COUNT(*)/SUM(COUNT(*)) OVER (),2) AS pct
FROM v_enc GROUP BY readmitted ORDER BY n DESC;

-- ---------------------------------------------------------------------
-- 3. Readmission rate by AGE
-- ---------------------------------------------------------------------
SELECT age, COUNT(*) AS encounters, SUM(target) AS readmits,
       ROUND(100.0*AVG(target),2) AS readm_rate_pct
FROM v_enc GROUP BY age ORDER BY age;

-- ---------------------------------------------------------------------
-- 4. Readmission rate by GENDER
-- ---------------------------------------------------------------------
SELECT gender, COUNT(*) AS encounters, SUM(target) AS readmits,
       ROUND(100.0*AVG(target),2) AS readm_rate_pct
FROM v_enc GROUP BY gender ORDER BY encounters DESC;

-- ---------------------------------------------------------------------
-- 5. Readmission rate by RACE ('?' shown as Unknown)
-- ---------------------------------------------------------------------
SELECT CASE WHEN race='?' THEN 'Unknown' ELSE race END AS race,
       COUNT(*) AS encounters, SUM(target) AS readmits,
       ROUND(100.0*AVG(target),2) AS readm_rate_pct
FROM v_enc GROUP BY 1 ORDER BY encounters DESC;

-- ---------------------------------------------------------------------
-- 6. Readmission rate by ADMISSION TYPE (join to lookup)
-- ---------------------------------------------------------------------
SELECT COALESCE(NULLIF(t.description,''),'Unmapped/blank') AS admission_type,
       COUNT(*) AS encounters, SUM(v.target) AS readmits,
       ROUND(100.0*AVG(v.target),2) AS readm_rate_pct
FROM v_enc v
LEFT JOIN admission_type t ON t.admission_type_id = CAST(v.admission_type_id AS INTEGER)
GROUP BY 1 ORDER BY encounters DESC;

-- ---------------------------------------------------------------------
-- 7. Readmission rate by ADMISSION SOURCE (join)
-- ---------------------------------------------------------------------
SELECT COALESCE(NULLIF(s.description,''),'Unmapped/blank') AS admission_source,
       COUNT(*) AS encounters, SUM(v.target) AS readmits,
       ROUND(100.0*AVG(v.target),2) AS readm_rate_pct
FROM v_enc v
LEFT JOIN admission_source s ON s.admission_source_id = CAST(v.admission_source_id AS INTEGER)
GROUP BY 1 HAVING COUNT(*) >= 100 ORDER BY encounters DESC;

-- ---------------------------------------------------------------------
-- 8. Readmission rate by DISCHARGE DISPOSITION (join) - key for exclusions
-- ---------------------------------------------------------------------
SELECT d.discharge_disposition_id AS id, d.description,
       COUNT(*) AS encounters, SUM(e.readmitted='<30') AS readmits,
       ROUND(100.0*AVG(e.readmitted='<30'),2) AS readm_rate_pct
FROM encounters e
LEFT JOIN discharge_disposition d
       ON d.discharge_disposition_id = CAST(e.discharge_disposition_id AS INTEGER)
GROUP BY d.discharge_disposition_id, d.description
HAVING COUNT(*) >= 50
ORDER BY encounters DESC;

-- ---------------------------------------------------------------------
-- 9. Readmission rate by PRIMARY DIAGNOSIS GROUP
-- ---------------------------------------------------------------------
SELECT diag_group, COUNT(*) AS encounters, SUM(target) AS readmits,
       ROUND(100.0*AVG(target),2) AS readm_rate_pct
FROM v_enc GROUP BY diag_group ORDER BY encounters DESC;

-- ---------------------------------------------------------------------
-- 10. Readmission rate by LENGTH-OF-STAY BAND
-- ---------------------------------------------------------------------
SELECT los_band, COUNT(*) AS encounters, SUM(target) AS readmits,
       ROUND(100.0*AVG(target),2) AS readm_rate_pct
FROM v_enc GROUP BY los_band ORDER BY MIN(los);

-- ---------------------------------------------------------------------
-- 11. Prior utilisation (inpatient visits) vs readmission
-- ---------------------------------------------------------------------
SELECT CASE WHEN CAST(number_inpatient AS INT)>=3 THEN '3+' ELSE number_inpatient END AS prior_inpatient,
       COUNT(*) AS encounters, ROUND(100.0*AVG(target),2) AS readm_rate_pct
FROM v_enc GROUP BY 1 ORDER BY 1;

-- ---------------------------------------------------------------------
-- 12. Two-way: age x admission type (CTE)
-- ---------------------------------------------------------------------
WITH x AS (
  SELECT age, COALESCE(NULLIF(t.description,''),'Unmapped') AS adm_type, target
  FROM v_enc v LEFT JOIN admission_type t
    ON t.admission_type_id = CAST(v.admission_type_id AS INTEGER)
)
SELECT age, adm_type, COUNT(*) AS n, ROUND(100.0*AVG(target),2) AS readm_rate_pct
FROM x GROUP BY age, adm_type HAVING COUNT(*) >= 200
ORDER BY readm_rate_pct DESC LIMIT 10;

-- =====================================================================
-- REPEAT-PATIENT ANALYSIS (window functions)
-- NOTE: the dataset has no admission date. encounter_id is used as a
-- chronological proxy (it increases with time in this dataset) - a stated
-- assumption to validate.
-- =====================================================================

-- 13. Encounters per patient distribution
WITH pe AS (SELECT patient_nbr, COUNT(*) AS n_enc FROM encounters GROUP BY patient_nbr)
SELECT CASE WHEN n_enc>=5 THEN '5+' ELSE CAST(n_enc AS TEXT) END AS encounters_per_patient,
       COUNT(*) AS patients,
       ROUND(100.0*COUNT(*)/SUM(COUNT(*)) OVER (),2) AS pct_patients
FROM pe GROUP BY 1 ORDER BY 1;

-- 14. ROW_NUMBER / COUNT OVER: visit sequence + readmission rate by visit number
WITH seq AS (
  SELECT patient_nbr, encounter_id, target,
         ROW_NUMBER() OVER (PARTITION BY patient_nbr ORDER BY CAST(encounter_id AS INTEGER)) AS visit_no,
         COUNT(*)     OVER (PARTITION BY patient_nbr)                                          AS total_visits
  FROM v_enc
)
SELECT CASE WHEN visit_no>=4 THEN '4+' ELSE CAST(visit_no AS TEXT) END AS visit_no,
       COUNT(*) AS encounters, ROUND(100.0*AVG(target),2) AS readm_rate_pct
FROM seq GROUP BY 1 ORDER BY 1;

-- 15. LAG: was the previous encounter of the same patient a <30 readmission?
WITH seq AS (
  SELECT patient_nbr, encounter_id, target,
         LAG(target) OVER (PARTITION BY patient_nbr
                           ORDER BY CAST(encounter_id AS INTEGER)) AS prev_target
  FROM v_enc
)
SELECT CASE WHEN prev_target IS NULL THEN 'First visit' 
            WHEN prev_target=1 THEN 'Prev visit readmitted <30'
            ELSE 'Prev visit not <30' END AS history,
       COUNT(*) AS encounters, ROUND(100.0*AVG(target),2) AS readm_rate_pct
FROM seq GROUP BY 1 ORDER BY 2 DESC;

-- 16. Patients with the most encounters
SELECT patient_nbr, COUNT(*) AS encounters, SUM(target) AS readmits_30d
FROM v_enc GROUP BY patient_nbr ORDER BY encounters DESC LIMIT 10;

-- 17. LEAKAGE CHECK: patients appearing in >1 encounter -> a random row split
--     would put the same patient in train and test. Use group split by patient_nbr.
SELECT COUNT(DISTINCT patient_nbr) AS patients,
       COUNT(*) AS encounters,
       SUM(CASE WHEN n>1 THEN 1 ELSE 0 END) AS encounters_from_repeat_patients,
       ROUND(100.0*SUM(CASE WHEN n>1 THEN 1 ELSE 0 END)/COUNT(*),2) AS pct_encounters_from_repeat_patients
FROM (SELECT patient_nbr, COUNT(*) OVER (PARTITION BY patient_nbr) AS n FROM v_enc);
