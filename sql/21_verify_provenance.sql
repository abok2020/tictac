-- 21_verify_provenance.sql
-- Purpose: Verify the provenance build (core.disease_target_study_drug)
-- Safe to rerun anytime after 20_provenance.sql

\echo '================================================='
\echo ' PROVENANCE VERIFICATION: disease_target_study_drug'
\echo '================================================='

-- 1) Basic cardinality
SELECT
  'core.disease_target_study_drug' AS table_name,
  COUNT(*) AS row_count
FROM core.disease_target_study_drug;

-- 2) Distinct coverage
SELECT
  COUNT(DISTINCT disease_target_id) AS distinct_disease_targets,
  COUNT(DISTINCT study_id)          AS distinct_studies,
  COUNT(DISTINCT drug_id)           AS distinct_drugs
FROM core.disease_target_study_drug;

-- 3) Coverage vs backbone (should be 798,543 in your build)
SELECT
  (SELECT COUNT(*) FROM core.disease_target) AS disease_target_backbone,
  (SELECT COUNT(DISTINCT disease_target_id) FROM core.disease_target_study_drug) AS disease_targets_with_provenance;

-- 4) Coverage vs entities (should be <= entity totals, typically equal for drugs)
SELECT
  (SELECT COUNT(*) FROM core.study) AS total_studies,
  (SELECT COUNT(DISTINCT study_id) FROM core.disease_target_study_drug) AS studies_used_in_provenance,
  (SELECT COUNT(*) FROM core.drug) AS total_drugs,
  (SELECT COUNT(DISTINCT drug_id) FROM core.disease_target_study_drug) AS drugs_used_in_provenance;

\echo '-------------------------------------------------'
\echo ' ORPHAN CHECKS (should be 0)'
\echo '-------------------------------------------------'

-- Even with FK constraints, these are good “belt-and-suspenders” checks.
SELECT COUNT(*) AS orphan_dt
FROM core.disease_target_study_drug x
LEFT JOIN core.disease_target dt ON dt.disease_target_id = x.disease_target_id
WHERE dt.disease_target_id IS NULL;

SELECT COUNT(*) AS orphan_study
FROM core.disease_target_study_drug x
LEFT JOIN core.study s ON s.study_id = x.study_id
WHERE s.study_id IS NULL;

SELECT COUNT(*) AS orphan_drug
FROM core.disease_target_study_drug x
LEFT JOIN core.drug d ON d.drug_id = x.drug_id
WHERE d.drug_id IS NULL;

\echo '-------------------------------------------------'
\echo ' DENSITY DIAGNOSTICS (helps catch skew/bad joins)'
\echo '-------------------------------------------------'

-- Top disease_targets by number of supporting studies/drugs (sample)
SELECT
  disease_target_id,
  COUNT(DISTINCT study_id) AS n_studies,
  COUNT(DISTINCT drug_id)  AS n_drugs,
  COUNT(*)                 AS n_links
FROM core.disease_target_study_drug
GROUP BY disease_target_id
ORDER BY n_links DESC
LIMIT 10;

-- Top studies by number of linked disease_targets/drugs (sample)
SELECT
  study_id,
  COUNT(DISTINCT disease_target_id) AS n_disease_targets,
  COUNT(DISTINCT drug_id)           AS n_drugs,
  COUNT(*)                          AS n_links
FROM core.disease_target_study_drug
GROUP BY study_id
ORDER BY n_links DESC
LIMIT 10;

-- Top drugs by breadth of disease_target coverage (sample)
SELECT
  drug_id,
  COUNT(DISTINCT disease_target_id) AS n_disease_targets,
  COUNT(DISTINCT study_id)          AS n_studies,
  COUNT(*)                          AS n_links
FROM core.disease_target_study_drug
GROUP BY drug_id
ORDER BY n_links DESC
LIMIT 10;

\echo '================================================='
\echo ' PROVENANCE VERIFICATION COMPLETE'
\echo '================================================='
