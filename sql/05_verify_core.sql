-- 05_verify_core.sql
-- Purpose: Verify core table cardinalities and integrity
-- Safe to run anytime after core tables are built

\echo '================================================='
\echo ' CORE DATABASE VERIFICATION'
\echo '================================================='

-- Disease–Target backbone
SELECT
  'core.disease_target' AS table_name,
  COUNT(*) AS row_count
FROM core.disease_target;

-- Study–Publication links
SELECT
  'core.study_publication' AS table_name,
  COUNT(*) AS row_count
FROM core.study_publication;

-- Publications
SELECT
  'core.publication' AS table_name,
  COUNT(*) AS row_count
FROM core.publication;

-- Studies
SELECT
  'core.study' AS table_name,
  COUNT(*) AS row_count
FROM core.study;

-- Drugs
SELECT
  'core.drug' AS table_name,
  COUNT(*) AS row_count
FROM core.drug;

\echo '-------------------------------------------------'
\echo ' CORE COVERAGE CHECKS'
\echo '-------------------------------------------------'

-- Disease_target coverage vs metrics (must be 1:1)
SELECT
  COUNT(*) AS disease_targets,
  (SELECT COUNT(*) FROM core.disease_target_metrics) AS disease_target_metrics
FROM core.disease_target;

-- Orphan checks (should all be 0)
SELECT
  COUNT(*) AS orphan_disease_targets
FROM core.disease_target dt
LEFT JOIN core.disease d ON d.disease_id = dt.disease_id
LEFT JOIN core.target  t ON t.target_id  = dt.target_id
WHERE d.disease_id IS NULL OR t.target_id IS NULL;

SELECT
  COUNT(*) AS orphan_study_publications
FROM core.study_publication sp
LEFT JOIN core.study s ON s.study_id = sp.study_id
LEFT JOIN core.publication p ON p.publication_id = sp.publication_id
WHERE s.study_id IS NULL OR p.publication_id IS NULL;

SELECT
  COUNT(*) AS orphan_drug_names
FROM core.drug_name dn
LEFT JOIN core.drug d ON d.drug_id = dn.drug_id
WHERE d.drug_id IS NULL;

\echo '-------------------------------------------------'
\echo ' CORE INTEGRITY CHECKS'
\echo '-------------------------------------------------'

-- Preferred name guarantees
SELECT
  COUNT(*) AS drugs_without_preferred_name
FROM core.drug d
LEFT JOIN core.drug_name dn
  ON dn.drug_id = d.drug_id AND dn.is_preferred
WHERE dn.drug_id IS NULL;

SELECT
  COUNT(*) AS diseases_without_preferred_name
FROM core.disease d
LEFT JOIN core.disease_name dn
  ON dn.disease_id = d.disease_id AND dn.is_preferred
WHERE dn.disease_id IS NULL;

\echo '================================================='
\echo ' CORE VERIFICATION COMPLETE'
\echo '================================================='
