-- 60_materialize.sql

-- 1) Materialize the wide/probe view
DROP MATERIALIZED VIEW IF EXISTS core.mv_tictac_associations;
CREATE MATERIALIZED VIEW core.mv_tictac_associations AS
SELECT * FROM core.v_tictac_associations;

-- Indexes for common filters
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

-- 2) Materialize the 1-row-per-disease_target summary (dashboard-fast)
DROP MATERIALIZED VIEW IF EXISTS core.mv_disease_target_summary;
CREATE MATERIALIZED VIEW core.mv_disease_target_summary AS
SELECT * FROM core.v_disease_target_summary;

CREATE UNIQUE INDEX IF NOT EXISTS mv_dt_summary_key
  ON core.mv_disease_target_summary (disease_target);

CREATE INDEX IF NOT EXISTS mv_dt_summary_doid
  ON core.mv_disease_target_summary (doid);

CREATE INDEX IF NOT EXISTS mv_dt_summary_gene
  ON core.mv_disease_target_summary (gene_symbol);

CREATE INDEX IF NOT EXISTS mv_dt_summary_tdl
  ON core.mv_disease_target_summary (idgTDL);

CREATE INDEX IF NOT EXISTS mv_dt_summary_counts
  ON core.mv_disease_target_summary (n_publications, n_studies, n_drugs);
