-- 75_data_quality_checks.sql
-- Purpose: Automated data quality checks for TICTAC (restored build)
-- Safe to rerun; read-only checks.

\echo '================================================='
\echo ' TICTAC DATA QUALITY CHECKS'
\echo ' Database: ' :DBNAME
\echo ' Run at: ' `date`
\echo '================================================='

-- -------------------------------------------------
-- A) Core invariants (row counts)
-- -------------------------------------------------
\echo ''
\echo '--- A) Core invariants (expected stable counts) ---'

SELECT 'core.disease_target' AS object, COUNT(*) AS row_count
FROM core.disease_target;

SELECT 'core.disease_target_study_drug' AS object, COUNT(*) AS row_count
FROM core.disease_target_study_drug;

SELECT 'core.mv_tictac_associations' AS object, COUNT(*) AS row_count
FROM core.mv_tictac_associations;

SELECT 'core.mv_disease_target_summary_plus' AS object, COUNT(*) AS row_count
FROM core.mv_disease_target_summary_plus;

-- Check that evidence MV matches provenance table size
SELECT
  (SELECT COUNT(*) FROM core.disease_target_study_drug) AS provenance_rows,
  (SELECT COUNT(*) FROM core.mv_tictac_associations)    AS mv_rows,
  ((SELECT COUNT(*) FROM core.disease_target_study_drug) =
   (SELECT COUNT(*) FROM core.mv_tictac_associations))  AS provenance_matches_mv;

-- -------------------------------------------------
-- B) Study metadata completeness + URL validity
-- -------------------------------------------------
\echo ''
\echo '--- B) Study metadata completeness & URL validity ---'

SELECT
  COUNT(*) AS total_core_studies,
  COUNT(*) FILTER (WHERE official_title IS NOT NULL) AS studies_with_title,
  ROUND(100.0 * COUNT(*) FILTER (WHERE official_title IS NOT NULL) / NULLIF(COUNT(*),0), 2) AS pct_with_title,
  COUNT(*) FILTER (WHERE start_date IS NOT NULL) AS studies_with_start_date,
  ROUND(100.0 * COUNT(*) FILTER (WHERE start_date IS NOT NULL) / NULLIF(COUNT(*),0), 2) AS pct_with_start_date
FROM core.study;

SELECT
  COUNT(*) FILTER (WHERE study_url IS NULL) AS null_urls,
  COUNT(*) FILTER (WHERE study_url NOT LIKE 'https://clinicaltrials.gov/study/NCT%') AS malformed_urls
FROM core.study;

-- -------------------------------------------------
-- C) Placeholder / future date diagnostics
-- -------------------------------------------------
\echo ''
\echo '--- C) Future dates and zero-enrollment by status ---'

SELECT
  overall_status,
  COUNT(*) AS studies,
  COUNT(*) FILTER (WHERE start_date > CURRENT_DATE) AS future_start_dates,
  COUNT(*) FILTER (WHERE enrollment = 0) AS zero_enrollment
FROM core.study
GROUP BY overall_status
ORDER BY studies DESC;

\echo ''
\echo '--- C2) Withdrawn + zero-enrollment ratio ---'

SELECT
  COUNT(*) FILTER (WHERE overall_status='WITHDRAWN') AS withdrawn_total,
  COUNT(*) FILTER (WHERE overall_status='WITHDRAWN' AND enrollment=0) AS withdrawn_enrollment_zero,
  ROUND(
    100.0 * COUNT(*) FILTER (WHERE overall_status='WITHDRAWN' AND enrollment=0)
    / NULLIF(COUNT(*) FILTER (WHERE overall_status='WITHDRAWN'), 0),
    2
  ) AS pct_withdrawn_zero_enrollment
FROM core.study;

-- -------------------------------------------------
-- D) Drug naming coverage (preferred names)
-- -------------------------------------------------
\echo ''
\echo '--- D) Drug naming coverage ---'

SELECT
  (SELECT COUNT(*) FROM core.drug) AS drugs_total,
  (SELECT COUNT(*) FROM core.drug_name) AS drug_names_total,
  (SELECT COUNT(*) FROM core.drug_name WHERE is_preferred) AS preferred_names_total;

SELECT
  COUNT(*) AS drugs_without_preferred_name
FROM core.drug d
LEFT JOIN core.drug_name dn
  ON dn.drug_id = d.drug_id AND dn.is_preferred
WHERE dn.drug_id IS NULL;

-- -------------------------------------------------
-- E) Publication URL sanity + linkage coverage
-- -------------------------------------------------
\echo ''
\echo '--- E) Publication URL sanity and study-publication linkage ---'

SELECT
  COUNT(*) AS publications_total,
  COUNT(*) FILTER (WHERE pubmed_url IS NULL) AS null_pubmed_urls,
  COUNT(*) FILTER (WHERE pubmed_url NOT LIKE 'https://pubmed.ncbi.nlm.nih.gov/%') AS malformed_pubmed_urls
FROM core.publication;

SELECT
  COUNT(*) AS study_publication_rows,
  COUNT(DISTINCT study_id) AS studies_with_publications,
  COUNT(DISTINCT publication_id) AS publications_linked
FROM core.study_publication;

-- -------------------------------------------------
-- F) Evidence distribution (quick skew checks)
-- -------------------------------------------------
\echo ''
\echo '--- F) Evidence distribution (top 10) ---'

\echo 'Top disease_target by evidence links'
SELECT
  disease_target_id,
  COUNT(*) AS evidence_links
FROM core.disease_target_study_drug
GROUP BY disease_target_id
ORDER BY evidence_links DESC
LIMIT 10;

\echo 'Top studies by evidence links'
SELECT
  study_id,
  COUNT(*) AS evidence_links
FROM core.disease_target_study_drug
GROUP BY study_id
ORDER BY evidence_links DESC
LIMIT 10;

\echo 'Top drugs by evidence links'
SELECT
  drug_id,
  COUNT(*) AS evidence_links
FROM core.disease_target_study_drug
GROUP BY drug_id
ORDER BY evidence_links DESC
LIMIT 10;

\echo ''
\echo '================================================='
\echo ' DATA QUALITY CHECKS COMPLETE'
\echo '================================================='
