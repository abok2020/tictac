CREATE INDEX IF NOT EXISTS idx_study_start_date ON core.study (start_date);
CREATE INDEX IF NOT EXISTS idx_study_status ON core.study (overall_status);
CREATE INDEX IF NOT EXISTS idx_study_type ON core.study (study_type);
