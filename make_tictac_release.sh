#!/usr/bin/env bash
set -euo pipefail

# ---- Config ----
DATE_TAG=$(date +%Y%m%d)
RELEASE_NAME="tictac_release_${DATE_TAG}"
DEST_BASE="/mnt/c/Users/abokj/Downloads"
SRC_BASE="$HOME/tictac"

DEST="$DEST_BASE/$RELEASE_NAME"

# ---- Create folder structure ----
echo "Creating release folder at:"
echo "  $DEST"
mkdir -p "$DEST/docs" "$DEST/sql"

# ---- Copy database dump ----
echo "Copying database dump..."
cp "$SRC_BASE/tictac_db.dump" "$DEST/"

# ---- Copy documentation ----
echo "Copying documentation..."
cp "$SRC_BASE/docs/how_to_explore_tictac.md" "$DEST/docs/"
cp "$SRC_BASE/docs/tictac_architecture_diagram.md" "$DEST/docs/"
cp "$SRC_BASE/docs/architectural_design_review.md" "$DEST/docs/"
cp "$SRC_BASE/docs/data_quality_appendix.md" "$DEST/docs/"

# ---- Copy SQL validation ----
echo "Copying data quality SQL..."
cp "$SRC_BASE/sql/75_data_quality_checks.sql" "$DEST/sql/"

# ---- Copy README ----
echo "Copying README..."
cp "$SRC_BASE/README.md" "$DEST/"

# ---- Final report ----
echo "--------------------------------------"
echo "TICTAC release created successfully:"
echo "  $DEST"
echo ""
echo "Contents:"
find "$DEST" -maxdepth 2 -type f
echo "--------------------------------------"
