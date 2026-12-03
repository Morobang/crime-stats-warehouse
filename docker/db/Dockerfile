# PostGIS 16 plus pgTAP (unit tests in SQL) and pg_prove (the test runner).
FROM postgis/postgis:16-3.5

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      postgresql-16-pgtap \
      libtap-parser-sourcehandler-pgtap-perl \
 && rm -rf /var/lib/apt/lists/*
