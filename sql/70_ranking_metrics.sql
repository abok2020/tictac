-- 70_ranking_metrics.sql
-- Integrate disease-target metrics + ranking into a single table keyed by disease_target_id.

CREATE TABLE IF NOT EXISTS core.disease_target_metrics (
  disease_target_id BIGINT PRIMARY KEY
    REFERENCES core.disease_target(disease_target_id) ON DELETE CASCADE,

  -- from disease_target_association_with_doid.tsv
  nDiseases BIGINT,
  nDrug BIGINT,
  nStud INTEGER,
  nPub BIGINT,
  nStudyNewness DOUBLE PRECISION,
  nPublicationWeighted DOUBLE PRECISION,
  meanRankScore DOUBLE PRECISION,

  -- from ranking_info.tsv
  meanRank DOUBLE PRECISION,
  percentile_meanRank DOUBLE PRECISION,
  nDiseases_rank INTEGER,
  nDrug_rank INTEGER,
  nStud_rank INTEGER,
  nPub_rank INTEGER,
  nStudyNewness_rank INTEGER,
  nPublicationWeighted_rank INTEGER,

  loaded_at TIMESTAMPTZ DEFAULT now()
);

-- Helpful index (optional but useful)
CREATE INDEX IF NOT EXISTS idx_dtm_meanRankScore
  ON core.disease_target_metrics (meanRankScore);

-- 1) Load base metrics from staging.disease_target_association_raw
INSERT INTO core.disease_target_metrics (
  disease_target_id, nDiseases, nDrug, nStud, nPub,
  nStudyNewness, nPublicationWeighted, meanRankScore
)
SELECT
  dt.disease_target_id,
  r.nDiseases, r.nDrug, r.nStud, r.nPub,
  r.nStudyNewness, r.nPublicationWeighted, r.meanRankScore
FROM staging.disease_target_association_raw r
JOIN core.disease d
  ON d.doid = split_part(r.doid_uniprot, '_', 1)
JOIN core.target t
  ON t.uniprot_id = split_part(r.doid_uniprot, '_', 2)
JOIN core.disease_target dt
  ON dt.disease_id = d.disease_id AND dt.target_id = t.target_id
ON CONFLICT (disease_target_id) DO UPDATE
SET
  nDiseases = EXCLUDED.nDiseases,
  nDrug = EXCLUDED.nDrug,
  nStud = EXCLUDED.nStud,
  nPub = EXCLUDED.nPub,
  nStudyNewness = EXCLUDED.nStudyNewness,
  nPublicationWeighted = EXCLUDED.nPublicationWeighted,
  meanRankScore = EXCLUDED.meanRankScore,
  loaded_at = now();

-- 2) Load ranking values from staging.ranking_info_raw
INSERT INTO core.disease_target_metrics (
  disease_target_id, meanRank, percentile_meanRank, meanRankScore,
  nDiseases_rank, nDrug_rank, nStud_rank, nPub_rank,
  nStudyNewness_rank, nPublicationWeighted_rank
)
SELECT
  dt.disease_target_id,
  r.meanRank,
  r.percentile_meanRank,
  r.meanRankScore,
  r.nDiseases_rank,
  r.nDrug_rank,
  r.nStud_rank,
  r.nPub_rank,
  r.nStudyNewness_rank,
  r.nPublicationWeighted_rank
FROM staging.ranking_info_raw r
JOIN core.disease d
  ON d.doid = split_part(r.doid_uniprot, '_', 1)
JOIN core.target t
  ON t.uniprot_id = split_part(r.doid_uniprot, '_', 2)
JOIN core.disease_target dt
  ON dt.disease_id = d.disease_id AND dt.target_id = t.target_id
ON CONFLICT (disease_target_id) DO UPDATE
SET
  meanRank = EXCLUDED.meanRank,
  percentile_meanRank = EXCLUDED.percentile_meanRank,
  -- preserve existing meanRankScore if ranking file provides NULL
  meanRankScore = COALESCE(EXCLUDED.meanRankScore, core.disease_target_metrics.meanRankScore),
  nDiseases_rank = EXCLUDED.nDiseases_rank,
  nDrug_rank = EXCLUDED.nDrug_rank,
  nStud_rank = EXCLUDED.nStud_rank,
  nPub_rank = EXCLUDED.nPub_rank,
  nStudyNewness_rank = EXCLUDED.nStudyNewness_rank,
  nPublicationWeighted_rank = EXCLUDED.nPublicationWeighted_rank,
  loaded_at = now();
