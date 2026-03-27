-- 63_rebuild_assoc_view_and_mv.sql
-- Safe rebuild of core.v_tictac_associations + core.mv_tictac_associations
-- Adds study metadata fields to the view + rebuilds the MV schema.

\echo '== Dropping dependent materialized view (if exists) =='
DROP MATERIALIZED VIEW IF EXISTS core.mv_tictac_associations;

\echo '== Dropping logical view (if exists) =='
DROP VIEW IF EXISTS core.v_tictac_associations;

\echo '== Recreating logical view with study metadata fields =='
CREATE VIEW core.v_tictac_associations AS
SELECT
    d.doid,
    d.preferred_name AS disease_name,

    t.uniprot_id AS uniprot,
    t.gene_symbol,
    t.protein_name AS tcrdTargetName,
    t.idg_tdl AS idgTDL,

    st.nct_id,

    -- NEW: Study metadata from AACT / ClinicalTrials.gov
    st.official_title,
    st.study_type,
    st.phase,
    st.overall_status,
    st.start_date,
    st.completion_date,
    st.enrollment,
    st.study_url,
    st.source AS study_source,

    dr.cid AS CID,
    dr.molecule_chembl_id,
    dr.target_chembl_id,

    COALESCE(dn_pref.drug_name, dn_any.drug_name) AS drug_name,

    (d.doid || '_' || t.uniprot_id) AS disease_target

FROM core.disease_target_study_drug dtsd
JOIN core.disease_target dt
  ON dt.disease_target_id = dtsd.disease_target_id
JOIN core.disease d
  ON d.disease_id = dt.disease_id
JOIN core.target t
  ON t.target_id = dt.target_id
JOIN core.study st
  ON st.study_id = dtsd.study_id
JOIN core.drug dr
  ON dr.drug_id = dtsd.drug_id

LEFT JOIN LATERAL (
    SELECT dn.drug_name
    FROM core.drug_name dn
    WHERE dn.drug_id = dr.drug_id
      AND dn.is_preferred = TRUE
    LIMIT 1
) dn_pref ON TRUE

LEFT JOIN LATERAL (
    SELECT dn.drug_name
    FROM core.drug_name dn
    WHERE dn.drug_id = dr.drug_id
    ORDER BY length(dn.drug_name) ASC, dn.drug_name ASC
    LIMIT 1
) dn_any ON TRUE;

\echo '== Recreating materialized view =='
CREATE MATERIALIZED VIEW core.mv_tictac_associations AS
SELECT * FROM core.v_tictac_associations;

\echo '== Recreating indexes =='
CREATE INDEX IF NOT EXISTS mv_assoc_doid_idx
  ON core.mv_tictac_associations (doid);

CREATE INDEX IF NOT EXISTS mv_assoc_uniprot_idx
  ON core.mv_tictac_associations (uniprot);

CREATE INDEX IF NOT EXISTS mv_assoc_gene_symbol_idx
  ON core.mv_tictac_associations (gene_symbol);

CREATE INDEX IF NOT EXISTS mv_assoc_disease_target_idx
  ON core.mv_tictac_associations (disease_target);

CREATE INDEX IF NOT EXISTS mv_assoc_nct_idx
  ON core.mv_tictac_associations (nct_id);

CREATE INDEX IF NOT EXISTS mv_assoc_molchembl_idx
  ON core.mv_tictac_associations (molecule_chembl_id);

-- Optional, helpful for filtering by study properties
CREATE INDEX IF NOT EXISTS mv_assoc_status_idx
  ON core.mv_tictac_associations (overall_status);

CREATE INDEX IF NOT EXISTS mv_assoc_start_date_idx
  ON core.mv_tictac_associations (start_date);

\echo '== DONE =='
