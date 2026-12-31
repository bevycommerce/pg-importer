# pg-importer
Imports PostgreSQL dumps and makes them available for viewing.


Make sure you have a file called `data.dump` in the top directory.

The password defaults to `admin`. To change it, run `make generate-password` to save a random one to `.env`, or copy `.env.example` to `.env` and set `ADMIN_PASSWORD` yourself.

Then run `make up`.

Go to `localhost:80` and log in with username `admin@admin.com` and password `admin`, or the one you set in `.env`.

Under `Servers`, click the arrow next to `Postgres` to connect. If no databases show up, close and reopen it.

To connect with another client, run `make get-connection-string`. It prints standard and JDBC strings, each for this machine (`localhost`) and with its public IP address for connecting from elsewhere. Run `make generate-password` before the first `make up`, so the database isn't public with the password `admin`.

If the connection fails, run `make dblogsf` and wait for the a log that says `database system is ready to accept connections`, try again.

## Connect Claude

`make mcp` runs an MCP server that gives Claude full access to the database over HTTPS. It can run on any machine with Docker.

1. Point a hostname at that machine and open port 443.
2. In `.env`, set `MCP_HOST` to the hostname, `MCP_TOKEN` to the output of `openssl rand -hex 32`, and `DATABASE_URL` to the public IP string from `make get-connection-string`.
3. Run `make mcp`.
4. In Claude, add `https://<MCP_HOST>/mcp` as a custom connector, with the header `Authorization: Bearer <MCP_TOKEN>`.

To switch to another database server, change `DATABASE_URL` and run `make mcp` again.

Anyone with the token can change or delete everything, so keep it secret and run `make backup` before big changes.

Enjoy viewing your data.
