-- 50_summary_views.sql
-- 1 row per disease_target with counts and labels.

CREATE OR REPLACE VIEW core.v_disease_target_summary AS
WITH dt_counts AS (
  SELECT
    dtsd.disease_target_id,
    COUNT(DISTINCT dtsd.drug_id)  AS n_drugs,
    COUNT(DISTINCT dtsd.study_id) AS n_studies
  FROM core.disease_target_study_drug dtsd
  GROUP BY dtsd.disease_target_id
),
dt_pubs AS (
  SELECT
    dtsd.disease_target_id,
    COUNT(DISTINCT sp.publication_id) AS n_publications
  FROM core.disease_target_study_drug dtsd
  JOIN core.study_publication sp
    ON sp.study_id = dtsd.study_id
  GROUP BY dtsd.disease_target_id
)
SELECT
  d.doid,
  d.preferred_name AS disease_name,
  t.uniprot_id     AS uniprot,
  t.gene_symbol,
  t.protein_name   AS tcrdTargetName,
  t.idg_tdl        AS idgTDL,
  (d.doid || '_' || t.uniprot_id) AS disease_target,

  COALESCE(c.n_drugs, 0)        AS n_drugs,
  COALESCE(c.n_studies, 0)      AS n_studies,
  COALESCE(p.n_publications, 0) AS n_publications

FROM core.disease_target dt
JOIN core.disease d ON d.disease_id = dt.disease_id
JOIN core.target  t ON t.target_id  = dt.target_id
LEFT JOIN dt_counts c ON c.disease_target_id = dt.disease_target_id
LEFT JOIN dt_pubs   p ON p.disease_target_id = dt.disease_target_id;
