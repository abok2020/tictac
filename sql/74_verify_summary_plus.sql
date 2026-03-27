-- 74_verify_summary_plus.sql
-- Purpose: Verify A/B/C/D outputs exist and have expected cardinality.

\echo '================================================='
\echo ' VERIFY SUMMARY + METRICS LAYER'
\echo '================================================='

\echo '--- Materialized views present? ---'
SELECT schemaname, matviewname
FROM pg_matviews
WHERE schemaname='core'
  AND matviewname IN (
    'mv_tictac_associations',
    'mv_disease_target_summary',
    'mv_disease_target_summary_plus'
  )
ORDER BY matviewname;

\echo '--- Row counts (key invariants) ---'
SELECT 'core.mv_tictac_associations' AS object, COUNT(*) AS row_count
FROM core.mv_tictac_associations;

SELECT 'core.mv_disease_target_summary' AS object, COUNT(*) AS row_count
FROM core.mv_disease_target_summary;

SELECT 'core.mv_disease_target_summary_plus' AS object, COUNT(*) AS row_count
FROM core.mv_disease_target_summary_plus;

\echo '--- Coverage checks ---'
SELECT
  (SELECT COUNT(*) FROM core.disease_target) AS disease_target_backbone,
  (SELECT COUNT(*) FROM core.mv_disease_target_summary) AS summary_rows,
  (SELECT COUNT(*) FROM core.disease_target_metrics) AS metrics_rows,
  (SELECT COUNT(*) FROM core.mv_disease_target_summary_plus) AS summary_plus_rows;

\echo '--- Metric range sanity ---'
SELECT MIN(meanRankScore) AS min_meanRankScore,
       MAX(meanRankScore) AS max_meanRankScore
FROM core.mv_disease_target_summary_plus;

\echo '================================================='
\echo ' VERIFY COMPLETE'
\echo '================================================='
