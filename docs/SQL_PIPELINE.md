TICTAC SQL PIPELINE - OVERVIEW

| Step | Script                                  | Purpose                                              | Key Outputs                     |
| ---- | --------------------------------------- | ---------------------------------------------------- | ------------------------------- |
| 01   | `01_init_db.sql`                        | Initialize database, schemas, extensions             | Empty DB + schemas              |
| 02   | `02_staging_tables.sql`                 | Define raw staging tables                            | Staging layer                   |
| 03   | `03_copy_loads.sql`                     | Load raw TSV data into staging                       | Populated staging tables        |
| 04   | `04_verify_staging.sql`                 | Validate staging data integrity                      | Row counts, sanity checks       |
| 05   | `05_verify_core.sql`                    | Validate core schema readiness                       | Ensures clean transition        |
| 10   | `10_core_entities.sql`                  | Build normalized core tables (disease, target, drug) | Core data model                 |
| 20   | `20_provenance.sql`                     | Construct evidence/provenance layer                  | Disease–target–study–drug links |
| 21   | `21_verify_provenance.sql`              | Validate provenance integrity                        | Evidence consistency            |
| 30   | `30_views.sql`                          | Define analytical views                              | Query-friendly abstractions     |
| 31   | `31_update_v_tictac_associations.sql`   | Update association logic                             | Refined associations view       |
| 40   | `40_aact_studies_staging.sql`           | Stage AACT clinical trial data                       | Raw study data                  |
| 41   | `41_extend_core_study.sql`              | Extend core schema with study metadata               | Enhanced study table            |
| 42   | `42_backfill_core_study_from_aact.sql`  | Populate study data into core                        | Fully populated studies         |
| 43   | `43_study_indexes.sql`                  | Add indexes for performance                          | Faster queries                  |
| 50   | `50_summary_views.sql`                  | Build aggregated summary views                       | Precomputed metrics             |
| 60   | `60_materialize.sql`                    | Materialize heavy views                              | Performance optimization        |
| 63   | `63_rebuild_assoc_view_and_mv.sql`      | Rebuild association views + MVs                      | Synced analytical layer         |
| 70   | `70_ranking_metrics.sql`                | Compute ranking metrics (MeanRank, etc.)             | Scoring system                  |
| 72   | `72_mv_disease_target_summary_plus.sql` | Enhanced summary materialized view                   | API-ready dataset               |
| 73   | `73_build_summary_plus.sh`              | Script to build summary MV                           | Automation                      |
| 74   | `74_verify_summary_plus.sql`            | Validate summary layer                               | QA checks                       |
| 75   | `75_data_quality_checks.sql`            | Full data QA suite                                   | Final validation report         |

PIPELINE EXECUTION ORDER

psql -d tictac_db -f sql/01_init_db.sql
psql -d tictac_db -f sql/02_staging_tables.sql
psql -d tictac_db -f sql/03_copy_loads.sql
psql -d tictac_db -f sql/04_verify_staging.sql
psql -d tictac_db -f sql/05_verify_core.sql

psql -d tictac_db -f sql/10_core_entities.sql

psql -d tictac_db -f sql/20_provenance.sql
psql -d tictac_db -f sql/21_verify_provenance.sql

psql -d tictac_db -f sql/30_views.sql
psql -d tictac_db -f sql/31_update_v_tictac_associations.sql

psql -d tictac_db -f sql/40_aact_studies_staging.sql
psql -d tictac_db -f sql/41_extend_core_study.sql
psql -d tictac_db -f sql/42_backfill_core_study_from_aact.sql
psql -d tictac_db -f sql/43_study_indexes.sql

psql -d tictac_db -f sql/50_summary_views.sql
psql -d tictac_db -f sql/60_materialize.sql
psql -d tictac_db -f sql/63_rebuild_assoc_view_and_mv.sql

psql -d tictac_db -f sql/70_ranking_metrics.sql
psql -d tictac_db -f sql/72_mv_disease_target_summary_plus.sql

psql -d tictac_db -f sql/74_verify_summary_plus.sql
psql -d tictac_db -f sql/75_data_quality_checks.sql


DATA ARCHITETURE LAYER
| Layer      | Description               | Scripts |
| ---------- | ------------------------- | ------- |
| Staging    | Raw ingested data         | 02–04   |
| Core       | Normalized entities       | 10      |
| Provenance | Evidence linking          | 20–21   |
| Views      | Analytical joins          | 30–31   |
| Studies    | Clinical trial enrichment | 40–43   |
| Summary    | Aggregations + metrics    | 50–72   |
| QA         | Validation & checks       | 74–75   |



