-- Three layers, kept apart so the source is never modified in place:
--   raw       the CSV exactly as published (every column text, 'NA' kept as text)
--   warehouse the normalised relational model (built in phase 3/4)
--   audit     load runs and load issues: nothing is dropped silently

CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS warehouse;
CREATE SCHEMA IF NOT EXISTS audit;

CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS pgtap;

COMMENT ON SCHEMA raw       IS 'Untouched copy of the SAPS annual crime records CSV (DataFirst v1.5).';
COMMENT ON SCHEMA warehouse IS 'Normalised model: geography, stations, name history, crime types, counts.';
COMMENT ON SCHEMA audit     IS 'Load runs and per-row load issues, for reconciliation.';
