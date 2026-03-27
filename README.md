cat > README.md <<'EOF'
# TICTAC_DB

TICTAC_DB is a provenance-first biomedical evidence database linking:

- diseases
- molecular targets
- drugs
- clinical studies
- publications

It is designed as an evidence exploration and ranking system, with normalized core tables, provenance link tables, and read-optimized materialized views.

## Repository contents

- `sql/` — build, load, materialization, ranking, and QA SQL scripts
- `docs/` — design review, exploration notes, architecture, and data documentation
- `site/` — lightweight GitHub Pages site
- `build_all.sh` — end-to-end local build script
- `make_tictac_release.sh` — release packaging helper
- `tictac_db.dump` — database dump artifact (if included in this repo)

## Core ideas

- provenance-first modeling
- canonical identifiers (DOID, UniProt, ChEMBL, NCT, PMID)
- materialized exploration surfaces
- reproducible build pipeline
- quality checks and release workflow

## Main exploration surfaces

- `core.mv_tictac_associations`
- `core.mv_disease_target_summary_plus`

## Build / restore

See:
- `docs/build/BUILD_AND_RESTORE.md`
- `docs/architecture/ARCHITECTURAL_DESIGN.md`

## GitHub Pages

Documentation site lives under `site/`.
EOF
