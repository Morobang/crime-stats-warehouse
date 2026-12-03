#!/usr/bin/env bash
# Apply db/migrations/V*.sql in version order, each in its own transaction, exactly once.
# Runs inside the db container: docker compose exec -T db bash /db/scripts/migrate.sh
set -euo pipefail

PSQL=(psql -X -q -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB")

"${PSQL[@]}" -c "
CREATE TABLE IF NOT EXISTS public.schema_migrations (
    version    text PRIMARY KEY,
    checksum   text NOT NULL,
    applied_at timestamptz NOT NULL DEFAULT now()
);"

applied=0
for file in $(ls /db/migrations/V*.sql | sort -V); do
    version=$(basename "$file" .sql)
    checksum=$(md5sum "$file" | cut -d' ' -f1)
    existing=$("${PSQL[@]}" -tAc "SELECT checksum FROM public.schema_migrations WHERE version = '$version'")

    if [[ -n "$existing" ]]; then
        if [[ "$existing" != "$checksum" ]]; then
            echo "ERROR: $version was edited after it was applied. Add a new migration instead." >&2
            exit 1
        fi
        continue
    fi

    echo "applying $version"
    "${PSQL[@]}" --single-transaction \
        -f "$file" \
        -c "INSERT INTO public.schema_migrations (version, checksum) VALUES ('$version', '$checksum')"
    applied=$((applied + 1))
done

echo "migrations applied: $applied"
