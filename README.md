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

`make up` also starts an MCP server that gives Claude full access to the database over HTTPS. It uses the hostname `pga.bevy.dev`, or the one you set as `MCP_HOST` in `.env`. pgAdmin is available there too.

1. In Cloudflare, point the hostname at this machine with the proxy on, and set the SSL mode to Full.
2. Open port 443 on this machine.
3. Run `make get-connection-string` and add the URL and header it prints to Claude as a custom connector.

To switch servers without changing anything in Claude, point the hostname at the new server and copy `MCP_TOKEN` to its `.env`.

Anyone with the token can change or delete everything, so keep it secret and run `make backup` before big changes.

Enjoy viewing your data.
