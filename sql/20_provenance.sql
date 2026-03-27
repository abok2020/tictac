DROP TABLE IF EXISTS core.disease_target_study_drug CASCADE;

CREATE TABLE core.disease_target_study_drug (
  disease_target_id BIGINT NOT NULL REFERENCES core.disease_target(disease_target_id) ON DELETE CASCADE,
  study_id BIGINT NOT NULL REFERENCES core.study(study_id) ON DELETE CASCADE,
  drug_id BIGINT NOT NULL REFERENCES core.drug(drug_id) ON DELETE CASCADE,
  source TEXT DEFAULT 'sddt_links',
  PRIMARY KEY (disease_target_id, study_id, drug_id)
);

CREATE INDEX IF NOT EXISTS idx_dtsd_dt ON core.disease_target_study_drug (disease_target_id);
CREATE INDEX IF NOT EXISTS idx_dtsd_study ON core.disease_target_study_drug (study_id);
CREATE INDEX IF NOT EXISTS idx_dtsd_drug ON core.disease_target_study_drug (drug_id);

INSERT INTO core.disease_target_study_drug (disease_target_id, study_id, drug_id, source)
SELECT DISTINCT
  dt.disease_target_id,
  st.study_id,
  dr.drug_id,
  'sddt_links'
FROM staging.sddt_links_raw s
JOIN core.disease d ON d.doid = s.doid
JOIN core.target t ON t.uniprot_id = s.uniprot
JOIN core.disease_target dt ON dt.disease_id = d.disease_id AND dt.target_id = t.target_id
JOIN core.study st ON st.nct_id = s.nct_id
JOIN core.drug dr ON dr.molecule_chembl_id = s.molecule_chembl_id
WHERE s.doid IS NOT NULL AND s.doid <> ''
  AND s.uniprot IS NOT NULL AND s.uniprot <> ''
  AND s.nct_id IS NOT NULL AND s.nct_id <> ''
  AND s.molecule_chembl_id IS NOT NULL AND s.molecule_chembl_id <> ''
ON CONFLICT DO NOTHING;
