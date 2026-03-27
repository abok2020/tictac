-- Disease-target association (wide metrics)
DROP TABLE IF EXISTS staging.disease_target_association_raw;
CREATE TABLE staging.disease_target_association_raw (
  doid_uniprot TEXT,
  gene_symbol TEXT,
  nDiseases BIGINT,
  nDrug BIGINT,
  nStud INTEGER,
  nPub BIGINT,
  nStudyNewness DOUBLE PRECISION,
  nPublicationWeighted DOUBLE PRECISION,
  meanRankScore DOUBLE PRECISION,
  nct_ids TEXT,     -- if array-like text in TSV
  pmids TEXT,       -- if array-like text in TSV
  doid TEXT         -- if present in your TSV
);

-- Ranking info
DROP TABLE IF EXISTS staging.ranking_info_raw;
CREATE TABLE staging.ranking_info_raw (
  doid_uniprot TEXT,
  meanRank DOUBLE PRECISION,
  percentile_meanRank DOUBLE PRECISION,
  meanRankScore DOUBLE PRECISION,
  nDiseases_rank INTEGER,
  nDrug_rank INTEGER,
  nStud_rank INTEGER,
  nPub_rank INTEGER,
  nStudyNewness_rank INTEGER,
  nPublicationWeighted_rank INTEGER
);

-- AACT raw refs (study-publication)
DROP TABLE IF EXISTS staging.study_refs_raw;
CREATE TABLE staging.study_refs_raw (
  id BIGINT,
  nct_id TEXT,
  reference_type TEXT,
  pmid TEXT,
  citation TEXT
);

-- AACT transformed/corrected (year + numeric ref type)
DROP TABLE IF EXISTS staging.study_refs_trans_raw;
CREATE TABLE staging.study_refs_trans_raw (
  nct_id TEXT,
  pmid TEXT,
  year DOUBLE PRECISION,
  reference_type DOUBLE PRECISION
);

-- SDDT links
DROP TABLE IF EXISTS staging.sddt_links_raw;
CREATE TABLE staging.sddt_links_raw (
  uniprot TEXT,
  cid TEXT,
  nct_id TEXT,
  doid TEXT,
  disease_term TEXT,
  itv_id TEXT,
  drug_name TEXT,
  target_chembl_id TEXT,
  molecule_chembl_id TEXT,
  gene_symbol TEXT,
  idgTDL TEXT
);

-- TCRD targets (full header-aligned to your file)
DROP TABLE IF EXISTS staging.tcrd_targets_raw;
CREATE TABLE staging.tcrd_targets_raw (
  tcrdTargetId TEXT,
  tcrdTargetName TEXT,
  tcrdTargetFamily TEXT,
  tdl TEXT,
  tcrdTargetType TEXT,
  idgList TEXT,
  tcrdProteinId TEXT,
  uniprotId TEXT,
  tcrdGeneSymbol TEXT,
  tcrdProteinFamily TEXT,
  ncbiGeneId TEXT,
  uniprotVersion TEXT,
  chr TEXT,
  tcrdProteinDescription TEXT,
  dtoId TEXT,
  dtoClass TEXT,
  ensemblProteinId TEXT,
  ensemblGeneId TEXT
);
