# SAPS Crime Records Warehouse

[![CI](https://github.com/Morobang/crime-stats-warehouse/actions/workflows/ci.yml/badge.svg)](https://github.com/Morobang/crime-stats-warehouse/actions/workflows/ci.yml)
![PostgreSQL 16](https://img.shields.io/badge/PostgreSQL-16-336791?logo=postgresql&logoColor=white)
![PostGIS](https://img.shields.io/badge/PostGIS-3.5-5CAE58)
![Tests: pgTAP](https://img.shields.io/badge/tests-pgTAP-blue)
[![License: MIT](https://img.shields.io/badge/code%20license-MIT-yellow.svg)](LICENSE)

21 years of South African Police Service crime statistics (2005/06–2025/26, one row per
police station per year) restructured from a single flat spreadsheet into a normalised,
tested PostgreSQL/PostGIS database.

> Work in progress. See [PLAN.md](PLAN.md) for status.

## Get the data

The source CSV is not in this repository. Download **SAPS Annual Crime Records 2005-2026, v1.5**
from DataFirst (<https://doi.org/10.25828/5MAW-4H90>) and save it as:

```text
data/raw/sapacr-2005-2026-v1.5.csv
```

## Run it

Requires Docker.

```bash
make all                     # Linux / macOS
.\scripts\tasks.ps1 all      # Windows PowerShell
```

This builds a PostGIS + pgTAP image, applies the migrations in `db/migrations`, and loads the
CSV unchanged into `raw.sapacr`. The load is checked against the file: it records the file's
SHA-256 and refuses to commit unless every data row was loaded.

Other targets: `up`, `down`, `reset` (deletes the database volume), `migrate`, `load-raw`, `test`, `psql`.

## Layout

```text
db/migrations/   versioned schema changes (V001__..., applied once, in order)
db/load/         load and transform SQL
db/scripts/      migrate / load / test scripts (run inside the container)
reference/       hand-built reference data (district → province, station renames)
tests/           pgTAP tests (tests/fixtures: synthetic CSV for CI)
.github/         CI workflow
docs/            findings, diagrams, performance notes
data/raw/        source data (git-ignored)
```

## Continuous integration

Every push builds the database image, applies all migrations (twice, to prove they are
idempotent), loads a small **synthetic** fixture ([tests/fixtures](tests/fixtures)) through the
same raw-load path, and runs the pgTAP tests. The real dataset is never used in CI.

## Licence

The code in this repository is MIT-licensed ([LICENSE](LICENSE)). The crime data is **not**
covered by that licence: it belongs to SAPS, is distributed by DataFirst under its own terms,
and is not included here.

## Citation

South African Police Service. *South African Police Service Annual Crime Records 2005-2026* [dataset].
Version 1.5. Pretoria: South African Police Service (SAPS) [producers], 2026.
Pretoria: DataFirst [distributor], 2026. DOI: <https://doi.org/10.25828/5MAW-4H90>
