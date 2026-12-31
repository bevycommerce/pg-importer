# pg-importer
Imports PostgreSQL dumps and makes them available for viewing.


Make sure you have a file called `data.dump` in the top directory.

The password defaults to `admin`. To change it, run `make generate-password` to save a random one to `.env`, or copy `.env.example` to `.env` and set `ADMIN_PASSWORD` yourself.

Then run `make up`.

Go to `localhost:80` and log in with username `admin@admin.com` and password `admin`, or the one you set in `.env`.

Under `Servers`, click the arrow next to `Postgres` to connect. If no databases show up, close and reopen it.

To connect with another client, run `make get-connection-string`. It prints standard and JDBC strings, each for this machine (`localhost`) and with its public IP address for connecting from elsewhere. Run `make generate-password` before the first `make up`, so the database isn't public with the password `admin`.

To connect Claude, open port 443 and add the URL and header from `make get-connection-string` as a custom connector. This gives Claude full access to the database.

If the connection fails, run `make dblogsf` and wait for the a log that says `database system is ready to accept connections`, try again.

Enjoy viewing your data.
