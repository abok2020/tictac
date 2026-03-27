Architectural Design Review: TICTAC_DB

Summary
TICTAC_DB is a provenance-first biomedical evidence knowledge base that deliberately separates:
Canonical entities (disease, target, drug, study, publication)
Evidence and provenance (how entities are connected and why)
Analytics surfaces (views and materialized views for exploration and performance)

This architecture is well suited for an exploratory scientific database: it is auditable, rebuildable, and user-oriented, while avoiding the common failure mode of opaque “association scores” without traceable evidence.

1. Core Philosophy: Provenance-First Evidence Modeling
The strongest design decision in TICTAC_DB is treating evidence as a first-class concept.

In this model:
An association does not mean simply “disease ↔ target exists”
Instead, it means:
a disease–target pair is supported by evidence via a specific drug and a specific study, with studies optionally supported by publications
This makes every claim inspectable and auditable.
Canonical entities with stable identifiers
TICTAC_DB relies on authoritative, stable identifiers as the backbone of the model:

Diseases: DOID
Targets: UniProt
Drugs: ChEMBL / PubChem
Studies: ClinicalTrials.gov NCT IDs
Publications: PubMed PMIDs

Names as label layers
Human-readable labels are modeled explicitly and separately:
disease_name
drug_name
This allows multiple names, synonyms, and future prioritization without corrupting entity identity.

Provenance tables

Traceability is preserved via explicit relationship tables:
disease_target
disease_target_study_drug
study_publication

No evidence is implicit; every relationship is recorded.

Performance layer

Read-optimized analytics are provided through:
mv_tictac_associations
mv_disease_target_summary_plus

Each layer can evolve independently, which is a hallmark of a robust data architecture.

2. Reproducibility and Operational Maturity

The database is operationally mature and reproducible:
A scripted build pipeline
Explicit staging and transformation steps

Sanity checks at multiple levels:
staging
core entities
provenance integrity
data quality diagnostics

A restore-able PostgreSQL dump with verified recovery
This ensures the database is not only correct, but repeatable and maintainable.

3. Fit-for-Purpose Evaluation
What users care about

TICTAC_DB is aligned with actual user needs:
Disease names
Gene / target names
Drug names and identifiers
Study identity and metadata
Publication citations and authoritative link-outs

The recent integration of AACT study metadata and ClinicalTrials.gov URLs is a major usability improvement and fits perfectly with the guiding principle:
Ingest high-value, stable metadata; link out for full authoritative detail.

Exploration experience

The database supports two complementary workflows:

Evidence-level exploration
mv_tictac_associations (~14.6 million rows)

Ranking and triage workflows
mv_disease_target_summary_plus (~798,000 disease–target pairs)

This allows users to both drill down and zoom out efficiently.

4. Strengths of the Physical Design
Constraints where they matter

Uniqueness constraints on identifiers (DOID, UniProt, ChEMBL, PMID, NCT) prevent duplication

Disease–target uniqueness prevents backbone inflation
Join tables use composite keys to avoid duplicate edges

Indexing strategy

Indexes are aligned with real exploratory usage patterns:
Disease and target access: doid, uniprot, gene_symbol

Drug and study access: molecule_chembl_id, nct_id
Provenance navigation: disease_target
Study filtering: overall_status, start_date

Materialized view strategy

Materialized views are used appropriately to:
avoid repeated heavy joins
provide stable query performance
offer a canonical entry point for analysts

Core tables remain authoritative; materialized views are projections.

5. Known Risks and Tradeoffs (and Why They’re Acceptable)
A. Registry data quirks (ClinicalTrials.gov)

Some withdrawn studies contain placeholder or future dates. Analysis shows:

anomalies are rare
they are highly explainable
they occur almost exclusively in WITHDRAWN studies with zero enrollment

Design decision: ingest values verbatim, document behavior, and recommend filters.
This preserves provenance and avoids silent data mutation.

B. Materialized view rebuild complexity

PostgreSQL requires dropping and recreating views when column signatures change. This is documented and handled explicitly via scripted rebuilds.

C. Wide MV as “API surface”

While users primarily query wide materialized views, core tables remain the source of truth. This separation is intentional and documented.

6. Data Modeling Improvements (Deferred, Not Required)

Potential future enhancements include:
richer study sponsor normalization
publication year and journal metadata
controlled vocabularies for study type and phase
deeper drug mechanism or class annotations

These are incremental improvements, not architectural corrections.

7. Operational Recommendations

Analysts should query:
core.mv_tictac_associations
core.mv_disease_target_summary_plus

ETL and build scripts own staging and core layers
Core tables are authoritative; MVs are read-optimized

Sanity and data quality checks should be run after each build

8. Positioning Statement

TICTAC is a provenance-first biomedical evidence knowledge base linking diseases, targets, drugs, studies, and publications. It prioritizes traceability, stable identifiers, and authoritative link-outs over opaque aggregation or exhaustive registry mirroring.

9. Final Verdict

The current TICTAC_DB model is fit for purpose as an evidence-linked exploration database:

It is traceable and auditable
It scales to tens of millions of evidence rows
It uses the correct core entities and relationships
It provides intuitive, performant exploration surfaces
It is operationally reproducible and well-documented

Remaining work is refinement, not re-architecture.
