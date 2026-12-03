# Plan: SAPS crime records → relational warehouse

**Story:** 21 years of SAPS station-level crime data (2005/06–2025/26), delivered as one flat
spreadsheet (24,316 rows × 38 columns), turned into a normalised, tested PostgreSQL/PostGIS database.

**Tone:** factual ("murder counts per station"). No "most dangerous town" rankings.

## Known problems in the source (from profiling, to be confirmed with exact counts in phase 2)

| # | Problem | Size |
|---|---|---|
| 1 | Renamed stations appear as two stations; old names lose location, new names cover only 1–3 years | ~38 stations without location; 96 not present in all 21 years |
| 2 | No province column (only municipality `loc_mn` and district `dc_mn`) | all rows |
| 3 | Wide layout: 32 crime types as columns | 32 columns |
| 4 | "Not recorded" vs zero mixed: `NA` for detailed sexual-offence types 2005–2008; all-zero rows | ~1,200 NA; 221 all-zero rows |
| 5 | Coordinates as text with decimal commas (`"23,8712"`) | all rows |
| 6 | Inconsistent name suffixes: `heidelberg (gp)`, `heidelberg(c)`, `hilton-kzn`, `middelburg(ec)` | dozens |
| 7 | Subtotal `sexual_offences` stored next to its 4 parts | 1 column |

## Before you start

- [ ] **Licence:** check DataFirst's terms on redistributing the CSV. Until confirmed, `data/raw/` stays git-ignored.
- [ ] Install Docker Desktop (not installed on this machine as of 2026-12-03).

## Phases

### 1. Set up
- [x] Folder structure, git repo, `.gitignore` (raw data excluded)
- [x] `docker-compose.yml`: PostGIS 16 + pgTAP image
- [x] Versioned migrations + runner (`db/migrations`, `db/scripts/migrate.sh`)
- [x] Raw load: verbatim `COPY` into `raw.sapacr`, checksum + row-count reconciliation in `audit.load_run`
- [x] `Makefile` and `scripts/tasks.ps1`
- [ ] First successful `make all` / `.\scripts\tasks.ps1 all`
- [ ] First commit and push to GitHub

### 2. Audit
- [ ] `docs/findings.md`: each problem above with exact counts, and the SQL that produced each count
- [ ] Queries saved in `db/audit/` so the numbers are reproducible

### 3. Design
- [ ] Before diagram (one flat table) and after diagram (ERD)
- [ ] One sentence per design decision
- [ ] Tables: `province` → `district` → `municipality`; `station`; `station_name_history`;
      `financial_year`; `crime_category` → `crime_type` (subtotals flagged); `crime_count`; `audit.load_issue`

### 4. Load
- [ ] `reference/district_province.csv` (53 districts → 9 provinces)
- [ ] SQL transform `raw` → `warehouse`, re-runnable
- [ ] `NA` → NULL (not recorded), never 0; all-zero rows flagged in `audit.load_issue`
- [ ] Reconciliation query: raw rows = loaded + logged

### 5. Renamed stations
- [ ] `reference/station_renames.csv`: old name, new name, effective year, source (gazette/news link)
- [ ] Verify the Eastern Cape hypothesis (King William's Town → Qonce, Grahamstown → Makhanda, Lady Frere → Cacadu, …)
- [ ] Load into `station_name_history`; one `station` per physical station

### 6. Analysis views
- [ ] Year-over-year change per station
- [ ] Province trends
- [ ] Top 10 stations by murder count
- [ ] Crime within 20 km of a point (PostGIS)

### 7. Performance
- [ ] Indexes; `EXPLAIN ANALYZE` before/after with timings in `docs/performance.md`

### 8. Tests (pgTAP, `tests/`)
- [ ] Counts reconcile
- [ ] No negative counts
- [ ] Each subtotal = sum of its parts
- [ ] Every station has a location or a logged issue
- [ ] Every renamed station's name history has no gaps
- [ ] GitHub Actions: run migrations + tests on every push

### 9. README
- [ ] Found → fixed table, both diagrams, one-command setup, 5 example queries with results, citation

### 10. Portfolio
- [ ] Project card with ERD as image
