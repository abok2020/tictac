#!/usr/bin/env bash
set -euo pipefail

BASE=$(psql -h localhost -U postgres -d "$DB" -Atc "SELECT COUNT(*) FROM core.disease_target;")
if [ "$BASE" = "0" ]; then
  echo "ERROR: core.disease_target is empty in $DB. Refusing to materialize."
  exit 1
fi

DB="${TICTAC_DB:-tictac_db_restored}"
#DB="tictac_db"
SQLDIR="$HOME/tictac/sql"

echo "== 30) Create wide association views =="
psql -h localhost -U postgres -d "$DB" -f "$SQLDIR/30_views.sql"

echo "== 50) Create summary views =="
psql -h localhost -U postgres -d "$DB" -f "$SQLDIR/50_summary_views.sql"

echo "== 60) Materialize core MVs =="
psql -h localhost -U postgres -d "$DB" -f "$SQLDIR/60_materialize.sql"

echo "== 70) Load ranking + metrics =="
psql -h localhost -U postgres -d "$DB" -f "$SQLDIR/70_ranking_metrics.sql"

echo "== 72) Build summary+metrics MV =="
psql -h localhost -U postgres -d "$DB" -f "$SQLDIR/72_mv_disease_target_summary_plus.sql"

echo "== DONE: summary + metrics layer built successfully =="
