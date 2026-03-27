#!/usr/bin/env bash
set -euo pipefail

DB="tictac_db"
SQLDIR="$HOME/tictac/sql"

psql -h localhost -U postgres -d "$DB" -f "$SQLDIR/01_init_db.sql"
psql -h localhost -U postgres -d "$DB" -f "$SQLDIR/02_staging_tables.sql"

# staging loads are interactive; keep in a separate script if you want:
# psql ... -f "$SQLDIR/03_copy_loads.sql"

psql -h localhost -U postgres -d "$DB" -f "$SQLDIR/10_core_entities.sql"
psql -h localhost -U postgres -d "$DB" -f "$SQLDIR/20_provenance.sql"
psql -h localhost -U postgres -d "$DB" -f "$SQLDIR/30_views.sql"
psql -h localhost -U postgres -d "$DB" -f "$SQLDIR/60_materialize.sql"
psql -h localhost -U postgres -d "$DB" -f "$SQLDIR/70_ranking_metrics.sql"
psql -h localhost -U postgres -d "$DB" -f "$SQLDIR/72_mv_disease_target_summary_plus.sql"

pg_dump -h localhost -U postgres -Fc "$DB" > "$HOME/tictac/tictac_db.dump"
echo "Dump written to $HOME/tictac/tictac_db.dump"
