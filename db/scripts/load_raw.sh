#!/usr/bin/env bash
# Load the source CSV verbatim into raw.sapacr and record the run in audit.load_run.
# Runs inside the db container: docker compose exec -T db bash /db/scripts/load_raw.sh
set -euo pipefail

FILE="${1:-/data/raw/sapacr-2005-2026-v1.5.csv}"

if [[ ! -f "$FILE" ]]; then
    echo "ERROR: $FILE not found." >&2
    echo "Download the CSV from https://doi.org/10.25828/5MAW-4H90 into data/raw/ (see README)." >&2
    exit 1
fi

sha=$(sha256sum "$FILE" | cut -d' ' -f1)
# Data rows = lines minus the header. Valid because no field contains a newline
# (checked during profiling: every line parses to exactly 38 fields).
expected=$(( $(wc -l < "$FILE") - 1 ))

echo "loading $FILE ($expected data rows, sha256 ${sha:0:12}...)"
psql -X -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" \
    -v file="$FILE" -v sha="$sha" -v expected="$expected" \
    -f /db/load/01_raw_load.sql
