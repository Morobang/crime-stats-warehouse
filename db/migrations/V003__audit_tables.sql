-- Every raw load is recorded with the file's checksum. The CHECK makes a short
-- or partial load impossible to commit: rows loaded must equal data rows in the file.
CREATE TABLE audit.load_run (
    load_run_id    integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source_file    text        NOT NULL,
    source_sha256  char(64)    NOT NULL,
    rows_in_file   integer     NOT NULL,
    rows_loaded    integer     NOT NULL,
    loaded_at      timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT load_run_reconciles CHECK (rows_loaded = rows_in_file)
);

-- Filled by the transform (phase 4): every value that was fixed, nulled or rejected, and why.
CREATE TABLE audit.load_issue (
    load_issue_id  bigint  GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source_row     integer NOT NULL,      -- raw.sapacr.source_row
    column_name    text,                  -- NULL when the issue is about the whole row
    raw_value      text,
    issue_code     text    NOT NULL,      -- e.g. 'NOT_RECORDED', 'ALL_ZERO_ROW', 'NO_LOCATION'
    action         text    NOT NULL CHECK (action IN ('fixed', 'nulled', 'rejected', 'flagged')),
    detail         text,
    logged_at      timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX load_issue_source_row_idx ON audit.load_issue (source_row);
CREATE INDEX load_issue_code_idx       ON audit.load_issue (issue_code);
