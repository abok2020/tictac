Data Quality Appendix

This appendix documents known data characteristics, coverage, and interpretation guidance for the TICTAC database. All values reflect the current canonical build: tictac_db_restored.

Evidence Backbone Integrity
TICTAC models disease–target associations and explicitly links them to studies and drugs.
Disease–target pairs: 798,543
Disease–target–study–drug evidence links: 14,559,882
Summary rows (1 row per disease–target): 798,543

The wide exploration surface:
core.mv_tictac_associations rows: 14,559,882

This confirms:
no row loss between provenance tables and exploration views
one row per distinct (disease, target, study, drug) evidence instance

Study Metadata Enrichment
Study records are enriched from the AACT studies extract, keyed by nct_id, and surfaced directly in core.mv_tictac_associations.
Stored study metadata
official_title
study_type
phase
overall_status
start_date
completion_date
enrollment
study_url (ClinicalTrials.gov link-out)
study_source

Coverage (current build)
Total studies (core.study): 195,220
Studies with title: 191,924 (~98.3%)
Studies with start date: 193,697 (~99.2%)

Study URLs:
null URLs: 0
malformed URLs: 0

Every study record includes a valid ClinicalTrials.gov URL of the form:

https://clinicaltrials.gov/study/<NCT_ID>

Placeholder / Future Dates
A small number of studies contain start dates in the future. These are overwhelmingly attributable to ClinicalTrials.gov registry artifacts, particularly for studies that were withdrawn before enrollment.
Observed distribution of future start dates:

Status	Count
NOT_YET_RECRUITING	27
WITHDRAWN	3
RECRUITING	1
SUSPENDED	1

Withdrawn studies are almost entirely zero-enrollment:
WITHDRAWN studies: 3,813
WITHDRAWN with enrollment = 0: 3,774 (~99%)

Policy
TICTAC ingests study metadata verbatim from authoritative sources to preserve provenance. Users should interpret dates in conjunction with overall_status and enrollment.

Recommended filter for time-based analysis
WHERE overall_status <> 'WITHDRAWN'
  AND (enrollment IS NULL OR enrollment > 0)
  AND (start_date IS NULL OR start_date <= CURRENT_DATE)

Known Scope Limitations
Clinical trial protocol details (arms, outcomes, eligibility, locations) are not ingested.
ClinicalTrials.gov remains the authoritative source for full study detail via study_url.
Publication metadata is limited to PMID, citation text, and PubMed URL.
Drug metadata focuses on identifiers and names; detailed bioactivity data is out of scope.

Interpretation Guidance
TICTAC is designed as an evidence-linked knowledge graph, not a full registry mirror. It prioritizes:
stable identifiers
explicit provenance
high-value summary metadata
authoritative external link-outs

This design supports exploration, filtering, and downstream analysis while avoiding schema bloat and refresh complexity.
“TICTAC exposes ~14.6 million evidence rows linking diseases, targets, drugs, and studies, with high-coverage study metadata and 100% valid ClinicalTrials.gov URLs. Data quirks like future dates are rare, explainable, and explicitly documented.”
