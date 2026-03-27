-- 72_mv_disease_target_summary_plus.sql
-- Dashboard-fast: 1 row per disease_target with counts + ranking/metrics.

DROP MATERIALIZED VIEW IF EXISTS core.mv_disease_target_summary_plus;

CREATE MATERIALIZED VIEW core.mv_disease_target_summary_plus AS
SELECT
  s.*,

  m.nDiseases,
  m.nDrug,
  m.nStud,
  m.nPub,
  m.nStudyNewness,
  m.nPublicationWeighted,
  m.meanRankScore,

  m.meanRank,
  m.percentile_meanRank,
  m.nDiseases_rank,
  m.nDrug_rank,
  m.nStud_rank,
  m.nPub_rank,
  m.nStudyNewness_rank,
  m.nPublicationWeighted_rank

FROM core.mv_disease_target_summary s
LEFT JOIN core.disease_target dt
  ON (dt.disease_id = (SELECT disease_id FROM core.disease WHERE doid = s.doid LIMIT 1))
 AND (dt.target_id  = (SELECT target_id  FROM core.target  WHERE uniprot_id = s.uniprot LIMIT 1))
LEFT JOIN core.disease_target_metrics m
  ON m.disease_target_id = dt.disease_target_id;
