# Linux/macOS/CI entry point. On Windows without make, use: .\scripts\tasks.ps1 <target>
COMPOSE := docker compose
EXEC    := $(COMPOSE) exec -T db

.PHONY: all up down reset migrate load-raw test psql

all: up migrate load-raw         ## start db, apply migrations, load raw CSV

up:                              ## build and start Postgres/PostGIS, wait until healthy
	$(COMPOSE) up -d --build --wait

down:                            ## stop the database (data kept)
	$(COMPOSE) down

reset:                           ## stop and DELETE the database volume
	$(COMPOSE) down -v

migrate:                         ## apply new migrations in db/migrations
	$(EXEC) bash /db/scripts/migrate.sh

load-raw:                        ## load data/raw CSV into raw.sapacr (re-runnable)
	$(EXEC) bash /db/scripts/load_raw.sh

test:                            ## run pgTAP tests in tests/
	$(EXEC) bash /db/scripts/test.sh

psql:                            ## open a psql shell
	$(COMPOSE) exec db sh -c 'psql -U "$$POSTGRES_USER" -d "$$POSTGRES_DB"'
