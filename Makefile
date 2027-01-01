.PHONY: up down wipe reset generate-password get-connection-string
up:
	PUBLIC_IP=$$(curl -4fsS --max-time 10 https://hooks.bevycommerce.com/healthcheck) docker compose up --build -d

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
	@echo "Saved a new ADMIN_PASSWORD to .env. Run 'make up' to apply it. An existing pgAdmin keeps its old login until 'make wipe'."

get-connection-string:
	@token=$$(sed -n 's/^ADMIN_PASSWORD=//p' .env 2>/dev/null | tail -n 1 | sed "s/^[\"']//; s/[\"']$$//"); \
	password=$$(printf '%s' "$$token" | sed 's/%/%25/g; s/@/%40/g; s/:/%3A/g; s|/|%2F|g; s/?/%3F/g; s/#/%23/g; s/&/%26/g; s/+/%2B/g'); \
	[ -n "$$token" ] || { echo "No ADMIN_PASSWORD in .env. Run 'make generate-password' first." >&2; exit 1; }; \
	ip=$$(curl -4fsS --max-time 10 https://hooks.bevycommerce.com/healthcheck | grep -Ex '[0-9.]+') \
		|| echo "Could not look up the public IP address." >&2; \
	echo "Standard (psql, DATABASE_URL):"; \
	for host in localhost $$ip; do printf '%s\n' "postgresql://admin:$$password@$$host:5432/mydatabase?sslmode=require&channel_binding=require"; done; \
	echo "JDBC (DataGrip):"; \
	for host in localhost $$ip; do printf '%s\n' "jdbc:postgresql://$$host:5432/mydatabase?user=admin&password=$$password&sslmode=require&channelBinding=require"; done; \
	echo "Claude (custom connector):"; \
	echo "https://$$ip.sslip.io/mcp"; \
	printf '%s\n' "Authorization: Bearer $$token"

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
