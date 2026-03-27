-- Always ensure URL is present (even if aact_studies is incomplete)
UPDATE core.study
SET study_url = 'https://clinicaltrials.gov/study/' || nct_id
WHERE study_url IS NULL;

-- Backfill metadata from AACT studies extract
UPDATE core.study s
SET
  official_title  = COALESCE(s.official_title, a.official_title),
  study_type      = COALESCE(s.study_type, a.study_type),
  phase           = COALESCE(s.phase, a.phase),
  overall_status  = COALESCE(s.overall_status, a.overall_status),
  start_date      = COALESCE(s.start_date, a.start_date),
  completion_date = COALESCE(s.completion_date, a.completion_date),
  enrollment      = COALESCE(s.enrollment, a.enrollment),
  source          = COALESCE(s.source, a.source)
FROM staging.aact_studies_raw a
WHERE s.nct_id = a.nct_id;
