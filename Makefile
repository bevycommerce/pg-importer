.PHONY: up down wipe reset generate-password generate-mcp-token get-connection-string

# MCP_HOST from .env, or a hostname that points to this machine's public IP address.
mcp_host = sed -n 's/^MCP_HOST=//p' .env | grep . \
	|| curl -4fsS --max-time 10 https://hooks.bevycommerce.com/healthcheck | grep -Ex '[0-9.]+' | tr . - | sed 's/$$/.sslip.io/'

up: generate-mcp-token
	MCP_HOST="$$($(mcp_host))" docker compose up --build -d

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

# Only saves a token if there isn't one yet.
generate-mcp-token:
	@umask 077; grep -qs '^MCP_TOKEN=.' .env \
		|| printf '\nMCP_TOKEN=%s\n' "$$(LC_ALL=C tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 32)" >> .env

get-connection-string: generate-mcp-token
	@password=$$(sed -n 's/^ADMIN_PASSWORD=//p' .env 2>/dev/null | tail -n 1 | sed "s/^[\"']//; s/[\"']$$//" \
		| sed 's/%/%25/g; s/@/%40/g; s/:/%3A/g; s|/|%2F|g; s/?/%3F/g; s/#/%23/g; s/&/%26/g; s/+/%2B/g'); \
	password=$${password:-admin}; \
	ip=$$(curl -4fsS --max-time 10 https://hooks.bevycommerce.com/healthcheck | grep -Ex '[0-9.]+') \
		|| echo "Could not look up the public IP address." >&2; \
	echo "Standard (psql, DATABASE_URL):"; \
	for host in localhost $$ip; do printf '%s\n' "postgresql://admin:$$password@$$host:5432/mydatabase"; done; \
	echo "JDBC (DataGrip):"; \
	for host in localhost $$ip; do printf '%s\n' "jdbc:postgresql://$$host:5432/mydatabase?user=admin&password=$$password"; done; \
	host=$$($(mcp_host)); \
	echo "Claude (custom connector):"; \
	echo "URL: https://$${host:-localhost}/mcp"; \
	echo "Header: Authorization: Bearer $$(sed -n 's/^MCP_TOKEN=//p' .env | tail -n 1)"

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
