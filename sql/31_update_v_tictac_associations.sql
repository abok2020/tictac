-- 31_update_v_tictac_associations.sql
-- Adds study metadata fields from core.study to the wide associations view.

CREATE OR REPLACE VIEW core.v_tictac_associations AS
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

    d.doid || '_' || t.uniprot_id AS disease_target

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
