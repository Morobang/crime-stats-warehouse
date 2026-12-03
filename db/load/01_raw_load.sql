-- Load the CSV verbatim into raw.sapacr. Safe to re-run: replaces the previous raw load.
-- Called by db/scripts/load_raw.sh, which passes :file, :sha and :expected.
-- Server-side COPY is used (not \copy) because psql does not expand variables in \copy;
-- the server and the mounted file are in the same container, so this works.

\set ON_ERROR_STOP on

BEGIN;

TRUNCATE raw.sapacr RESTART IDENTITY;

COPY raw.sapacr (
    year, station, loc_mn, dc_mn, longitude, latitude,
    dui, drug_crime, illegal_firearms, malicious_damage, arson, bank_robbery,
    burglary_nonres, burglary_res, carjacking, truck_hijacking, commercial_crime,
    common_assault, assault_gbh, robbery_nonres, robbery_res, cash_transit_robbery,
    aggr_robbery, common_robbery, murder, attempted_murder, attempted_sexoff, rape,
    sexual_assault, police_detected_sexoff, contact_sexoff, sexual_offences,
    kidnapping, shoplifting, stock_theft, vehicle_theft, theft_from_vehicle, other_theft
)
FROM :'file'
WITH (FORMAT csv, HEADER true);   -- no NULL option: 'NA' stays the text 'NA' in raw

-- Fails (and rolls back the whole load) if the counts differ: see load_run_reconciles.
INSERT INTO audit.load_run (source_file, source_sha256, rows_in_file, rows_loaded)
SELECT :'file', :'sha', :expected, count(*) FROM raw.sapacr;

COMMIT;

SELECT load_run_id, rows_in_file, rows_loaded, left(source_sha256, 12) AS sha256_prefix, loaded_at
FROM audit.load_run
ORDER BY load_run_id DESC
LIMIT 1;
