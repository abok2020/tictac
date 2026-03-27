TICTAC Database Release
Overview

TICTAC is a provenance-first biomedical evidence database linking:

Diseases (Disease Ontology / DOID)
Targets (genes/proteins; UniProt)
Drugs (ChEMBL / PubChem)
Studies (ClinicalTrials.gov / NCT IDs)
Publications (PubMed / PMID)

The database explicitly models evidence connecting disease–target pairs to drugs and studies, with full traceability and link-outs to authoritative external sources.
This release provides a prebuilt PostgreSQL database intended for exploration, analysis, and downstream integration.

What’s included
tictac_db.dump — PostgreSQL dump (schema + data + indexes + materialized views)

Documentation explaining:
how to explore the database
the architecture and design philosophy
data quality characteristics

A SQL script to validate data integrity after restore

Installation
1. Create an empty database
createdb tictac_db

2. Restore the dump
pg_restore -d tictac_db tictac_db.dump

The dump is in PostgreSQL custom format (-Fc) and must be restored with pg_restore.

Where to start querying

Evidence-level exploration (14.6M rows)
core.mv_tictac_associations

Disease–target summary with metrics (798k rows)
core.mv_disease_target_summary_plus


Example:

SELECT
  disease_name,
  gene_symbol,
  drug_name,
  official_title,
  overall_status,
  study_url
FROM core.mv_tictac_associations
LIMIT 25;

Study metadata
Clinical trial metadata is sourced from ClinicalTrials.gov (via AACT) and includes:

official title
study type, phase, status
dates and enrollment
direct URL to ClinicalTrials.gov

All studies include a valid study_url for authoritative verification.

Data quality notes

Evidence rows: 14,559,882
Disease–target pairs: 798,543

Study metadata coverage:

titles: ~98%
start dates: ~99%
URLs: 100%

Some withdrawn studies have zero enrollment and placeholder dates; this reflects upstream registry behavior and is documented.

Validation

After restoring the database, run:
psql -d tictac_db -f sql/75_data_quality_checks.sql


This will report row counts, metadata completeness, and known edge-case diagnostics.
Design philosophy (one sentence)

TICTAC is a provenance-first evidence graph that prioritizes traceability, stable identifiers, and authoritative link-outs over exhaustive ingestion of mutable registry details.
