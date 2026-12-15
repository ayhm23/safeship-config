#!/bin/sh
# Makes the login role paywallet_app with the password from PAYWALLET_APP_DB_PASSWORD.
# The Postgres image runs this file once, at the first start of an empty database.
set -eu

# The table owner is "postgres". It runs the migrations, and the first migration gives
# paywallet_app only the privileges that it needs (DESIGN §3).
# \getenv reads the password from the environment inside psql, so it is never on a command line.
# :'app_password' puts the value into the SQL as a correctly quoted string.
# log_min_error_statement = panic: if CREATE ROLE fails, Postgres does not write the failed
# statement (with the password) to the log. It is set for this session only.
psql --set ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<'SQL'
\getenv app_password PAYWALLET_APP_DB_PASSWORD
SET log_min_error_statement = panic;
CREATE ROLE paywallet_app LOGIN PASSWORD :'app_password';
SQL
