#!/usr/bin/env bash
# Run the pgTAP tests in tests/*.sql with pg_prove.
# Runs inside the db container: docker compose exec -T db bash /db/scripts/test.sh
set -euo pipefail

shopt -s nullglob
tests=(/tests/*.sql)
if (( ${#tests[@]} == 0 )); then
    echo "no tests yet (tests/*.sql): they arrive in phase 8"
    exit 0
fi

pg_prove -U "$POSTGRES_USER" -d "$POSTGRES_DB" --verbose "${tests[@]}"
