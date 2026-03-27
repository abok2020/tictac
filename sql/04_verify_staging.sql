-- 04_verify_staging.sql
-- Purpose: Verify that all staging tables are populated as expected
-- This script is SAFE to rerun at any time.

\echo '================================================='
\echo ' STAGING DATA VERIFICATION'
\echo '================================================='

-- Disease–target association
SELECT
  'staging.disease_target_association_raw' AS table_name,
  COUNT(*) AS row_count
FROM staging.disease_target_association_raw;

-- Ranking info
SELECT
  'staging.ranking_info_raw' AS table_name,
  COUNT(*) AS row_count
FROM staging.ranking_info_raw;

-- AACT study refs (raw)
SELECT
  'staging.study_refs_raw' AS table_name,
  COUNT(*) AS row_count
FROM staging.study_refs_raw;

-- AACT study refs (transformed)
SELECT
  'staging.study_refs_trans_raw' AS table_name,
  COUNT(*) AS row_count
FROM staging.study_refs_trans_raw;

-- SDDT links
SELECT
  'staging.sddt_links_raw' AS table_name,
  COUNT(*) AS row_count
FROM staging.sddt_links_raw;

-- TCRD targets
SELECT
  'staging.tcrd_targets_raw' AS table_name,
  COUNT(*) AS row_count
FROM staging.tcrd_targets_raw;

\echo '================================================='
\echo ' STAGING BASIC CONTENT CHECKS'
\echo '================================================='

-- Key field presence checks (spot failures early)
SELECT
  COUNT(*) FILTER (WHERE doid_uniprot IS NULL OR doid_uniprot = '') AS missing_doid_uniprot
FROM staging.disease_target_association_raw;

SELECT
  COUNT(*) FILTER (WHERE molecule_chembl_id IS NULL OR molecule_chembl_id = '') AS missing_molecule_chembl
FROM staging.sddt_links_raw;

SELECT
  COUNT(*) FILTER (WHERE nct_id IS NULL OR nct_id = '') AS missing_nct_id
FROM staging.sddt_links_raw;

SELECT
  COUNT(*) FILTER (WHERE pmid IS NULL OR pmid = '') AS missing_pmid
FROM staging.study_refs_raw;

\echo '================================================='
\echo ' STAGING VERIFICATION COMPLETE'
\echo '================================================='
