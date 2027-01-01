# pg-importer
Imports PostgreSQL dumps and makes them available for viewing.


Make sure you have a file called `data.dump` in the top directory.

Run `make generate-password` to save a random password to `.env`. Use a random one, because the database is open to the internet.

Then run `make up`.

Go to `localhost:80` and log in with username `admin@admin.com` and the password from `.env`.

Under `Servers`, click the arrow next to `Postgres` to connect. If no databases show up, close and reopen it.

To connect with another client, run `make get-connection-string`. It prints standard and JDBC strings, each for this machine (`localhost`) and with its public IP address for connecting from elsewhere. Port 5432 only accepts encrypted connections. Keep `channel_binding=require` (`channelBinding=require` for JDBC), which stops anyone in between from impersonating the server.

To connect Claude, open port 443 and add the URL and header from `make get-connection-string` as a custom connector. This gives Claude full access to the database.

If the connection fails, run `make dblogsf` and wait for the a log that says `database system is ready to accept connections`, try again.

Enjoy viewing your data.
