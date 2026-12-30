.PHONY: up down wipe reset generate-password
up:
	docker compose up --build -d

down:
	docker compose down

wipe:
	docker compose down -v

reset:
	docker system prune -a -f && docker volume prune -f

generate-password:
	@umask 077; touch .env; \
	other=$$(grep -v '^ADMIN_PASSWORD=' .env); \
	password=$$(LC_ALL=C tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 32); \
	{ [ -z "$$other" ] || printf '%s\n' "$$other"; echo "ADMIN_PASSWORD=$$password"; } > .env
	@echo "Saved a new ADMIN_PASSWORD to .env. It only applies to a new install (before the first 'make up', or after 'make wipe')."

backup:
	docker exec pg-importer-db-1 /usr/bin/pg_dump -U admin --clean mydatabase > backup.sql

restore:
	docker cp backup.sql pg-importer-db-1:/tmp/backup.sql
	docker exec pg-importer-db-1 psql -U admin -d mydatabase -f /tmp/backup.sql

dblogs:
	docker compose logs db

pgalogs:
	docker compose logs pgadmin

dblogsf:
	docker compose logs db -f

pgalogsf:
	docker compose logs pgadmin -f
