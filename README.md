# pg-importer
Imports PostgreSQL dumps and makes them available for viewing.


Make sure you have a file called `data.dump` in the top directory.

The password defaults to `admin`. To change it, run `make generate-password` to save a random one to `.env`, or copy `.env.example` to `.env` and set `ADMIN_PASSWORD` yourself.

Then run `make up`.

Go to `localhost:80` and log in with username `admin@admin.com` and password `admin`, or the one you set in `.env`.

Under `Servers`, open the dropdown and enter the same password for the `Postgres` server, check `Save Password` if desired.

If the connection fails, run `make dblogsf` and wait for the a log that says `database system is ready to accept connections`, try again.

Enjoy viewing your data.
