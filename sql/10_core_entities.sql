-- Disease + names
DROP TABLE IF EXISTS core.disease_name CASCADE;
DROP TABLE IF EXISTS core.disease CASCADE;

CREATE TABLE core.disease (
  disease_id BIGSERIAL PRIMARY KEY,
  doid TEXT NOT NULL UNIQUE,
  preferred_name TEXT
);

CREATE TABLE core.disease_name (
  disease_name_id BIGSERIAL PRIMARY KEY,
  disease_id BIGINT NOT NULL REFERENCES core.disease(disease_id) ON DELETE CASCADE,
  disease_name TEXT NOT NULL,
  source TEXT,
  is_preferred BOOLEAN DEFAULT FALSE,
  UNIQUE (disease_id, disease_name)
);

INSERT INTO core.disease (doid, preferred_name)
SELECT doid, MIN(disease_term)
FROM staging.sddt_links_raw
WHERE doid IS NOT NULL AND doid <> '' AND disease_term IS NOT NULL AND disease_term <> ''
GROUP BY doid;

INSERT INTO core.disease_name (disease_id, disease_name, source)
SELECT DISTINCT d.disease_id, s.disease_term, 'sddt_links'
FROM staging.sddt_links_raw s
JOIN core.disease d ON d.doid = s.doid
WHERE s.disease_term IS NOT NULL AND s.disease_term <> ''
ON CONFLICT DO NOTHING;

UPDATE core.disease_name dn
SET is_preferred = TRUE
FROM core.disease d
WHERE dn.disease_id = d.disease_id
  AND dn.disease_name = d.preferred_name;

-- Target
DROP TABLE IF EXISTS core.target CASCADE;
CREATE TABLE core.target (
  target_id BIGSERIAL PRIMARY KEY,
  uniprot_id TEXT NOT NULL UNIQUE,
  gene_symbol TEXT,
  protein_name TEXT,
  idg_tdl TEXT
);

INSERT INTO core.target (uniprot_id, gene_symbol, protein_name, idg_tdl)
SELECT DISTINCT
  uniprotId,
  tcrdGeneSymbol,
  tcrdTargetName,
  tdl
FROM staging.tcrd_targets_raw
WHERE uniprotId IS NOT NULL AND uniprotId <> '';

-- Disease_target backbone
DROP TABLE IF EXISTS core.disease_target CASCADE;
CREATE TABLE core.disease_target (
  disease_target_id BIGSERIAL PRIMARY KEY,
  disease_id BIGINT NOT NULL REFERENCES core.disease(disease_id) ON DELETE CASCADE,
  target_id BIGINT NOT NULL REFERENCES core.target(target_id) ON DELETE CASCADE,
  UNIQUE (disease_id, target_id)
);

INSERT INTO core.disease_target (disease_id, target_id)
SELECT DISTINCT
  d.disease_id,
  t.target_id
FROM staging.disease_target_association_raw r
JOIN core.disease d
  ON d.doid = split_part(r.doid_uniprot, '_', 1)
JOIN core.target t
  ON t.uniprot_id = split_part(r.doid_uniprot, '_', 2);

-- Drug + drug_name
DROP TABLE IF EXISTS core.drug_name CASCADE;
DROP TABLE IF EXISTS core.drug CASCADE;

CREATE TABLE core.drug (
  drug_id BIGSERIAL PRIMARY KEY,
  molecule_chembl_id TEXT UNIQUE,
  target_chembl_id TEXT,
  cid TEXT
);

CREATE TABLE core.drug_name (
  drug_name_id BIGSERIAL PRIMARY KEY,
  drug_id BIGINT NOT NULL REFERENCES core.drug(drug_id) ON DELETE CASCADE,
  drug_name TEXT NOT NULL,
  source TEXT DEFAULT 'sddt_links',
  is_preferred BOOLEAN DEFAULT FALSE,
  UNIQUE (drug_id, drug_name)
);

INSERT INTO core.drug (molecule_chembl_id, target_chembl_id, cid)
SELECT
  molecule_chembl_id,
  MIN(target_chembl_id),
  MIN(cid)
FROM staging.sddt_links_raw
WHERE molecule_chembl_id IS NOT NULL AND molecule_chembl_id <> ''
GROUP BY molecule_chembl_id;

INSERT INTO core.drug_name (drug_id, drug_name, source)
SELECT DISTINCT
  d.drug_id,
  s.drug_name,
  'sddt_links'
FROM staging.sddt_links_raw s
JOIN core.drug d ON d.molecule_chembl_id = s.molecule_chembl_id
WHERE s.drug_name IS NOT NULL AND s.drug_name <> ''
ON CONFLICT DO NOTHING;

UPDATE core.drug_name SET is_preferred = FALSE;

WITH name_counts AS (
  SELECT
    d.drug_id,
    s.drug_name,
    COUNT(*) AS cnt
  FROM staging.sddt_links_raw s
  JOIN core.drug d ON d.molecule_chembl_id = s.molecule_chembl_id
  WHERE s.drug_name IS NOT NULL AND s.drug_name <> ''
  GROUP BY d.drug_id, s.drug_name
),
ranked AS (
  SELECT
    drug_id,
    drug_name,
    ROW_NUMBER() OVER (PARTITION BY drug_id ORDER BY cnt DESC, length(drug_name) ASC, drug_name ASC) rn
  FROM name_counts
)
UPDATE core.drug_name dn
SET is_preferred = TRUE
FROM ranked r
WHERE dn.drug_id = r.drug_id
  AND dn.drug_name = r.drug_name
  AND r.rn = 1;

-- Publication
DROP TABLE IF EXISTS core.publication CASCADE;
CREATE TABLE core.publication (
  publication_id BIGSERIAL PRIMARY KEY,
  pmid TEXT NOT NULL UNIQUE,
  citation TEXT,
  publication_year INTEGER,
  pubmed_url TEXT
);

INSERT INTO core.publication (pmid, citation, pubmed_url)
SELECT
  pmid,
  MIN(citation),
  'https://pubmed.ncbi.nlm.nih.gov/' || pmid || '/'
FROM staging.study_refs_raw
WHERE pmid IS NOT NULL AND pmid <> ''
GROUP BY pmid;

UPDATE core.publication p
SET publication_year = CAST(r.year AS INTEGER)
FROM staging.study_refs_trans_raw r
WHERE p.pmid = r.pmid
  AND p.publication_year IS NULL
  AND r.year IS NOT NULL;

-- Study
DROP TABLE IF EXISTS core.study CASCADE;
CREATE TABLE core.study (
  study_id BIGSERIAL PRIMARY KEY,
  nct_id TEXT NOT NULL UNIQUE,
  study_title TEXT,
  phase TEXT,
  start_year INTEGER,
  clinicaltrials_url TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);

INSERT INTO core.study (nct_id, clinicaltrials_url)
SELECT DISTINCT nct_id, 'https://clinicaltrials.gov/study/' || nct_id
FROM (
  SELECT nct_id FROM staging.study_refs_raw WHERE nct_id IS NOT NULL AND nct_id <> ''
  UNION
  SELECT nct_id FROM staging.sddt_links_raw WHERE nct_id IS NOT NULL AND nct_id <> ''
) x
ON CONFLICT (nct_id) DO NOTHING;

-- Study_publication
DROP TABLE IF EXISTS core.study_publication CASCADE;
CREATE TABLE core.study_publication (
  study_id BIGINT NOT NULL REFERENCES core.study(study_id) ON DELETE CASCADE,
  publication_id BIGINT NOT NULL REFERENCES core.publication(publication_id) ON DELETE CASCADE,
  reference_type TEXT,
  PRIMARY KEY (study_id, publication_id)
);

CREATE INDEX IF NOT EXISTS idx_study_publication_study ON core.study_publication (study_id);
CREATE INDEX IF NOT EXISTS idx_study_publication_pub ON core.study_publication (publication_id);

INSERT INTO core.study_publication (study_id, publication_id, reference_type)
SELECT DISTINCT
  s.study_id,
  p.publication_id,
  r.reference_type
FROM staging.study_refs_raw r
JOIN core.study s ON s.nct_id = r.nct_id
JOIN core.publication p ON p.pmid = r.pmid
WHERE r.nct_id IS NOT NULL AND r.nct_id <> ''
  AND r.pmid IS NOT NULL AND r.pmid <> ''
ON CONFLICT DO NOTHING;
