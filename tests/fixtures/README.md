# Test fixtures

`sapacr_sample.csv` is **synthetic**: made-up stations and values in the same layout as the
SAPS CSV (38 columns, decimal-comma coordinates, `NA` values, an all-zero row, a station with
no location). CI uses it to exercise the raw load without needing the real dataset.
