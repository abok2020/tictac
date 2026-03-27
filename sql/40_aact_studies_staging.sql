CREATE TABLE IF NOT EXISTS staging.aact_studies_raw (
  nct_id           TEXT,
  study_type       TEXT,
  source           TEXT,
  phase            TEXT,
  overall_status   TEXT,
  start_date       DATE,
  completion_date  DATE,
  enrollment       INTEGER,
  official_title   TEXT
);
