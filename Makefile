.PHONY: up down wipe reset generate-password get-connection-string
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

get-connection-string:
	@ip=$$(curl -4fsS --max-time 10 https://checkip.amazonaws.com) || { echo "Could not look up the public IP address." >&2; exit 1; }; \
	password=$$(sed -n 's/^ADMIN_PASSWORD=//p' .env 2>/dev/null | tail -n 1 | sed "s/^[\"']//; s/[\"']$$//" \
		| sed 's/%/%25/g; s/@/%40/g; s/:/%3A/g; s|/|%2F|g; s/?/%3F/g; s/#/%23/g'); \
	printf '%s\n' "postgresql://admin:$${password:-admin}@$$ip:5432/mydatabase"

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
