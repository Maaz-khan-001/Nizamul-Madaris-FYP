#!/bin/sh
# Creates the three database roles the backend connects with.
# Runs once, when the database volume is first initialised.
set -eu

psql -v ON_ERROR_STOP=1 \
  --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
  -v db="$POSTGRES_DB" \
  -v owner_pw="$DB_OWNER_PASSWORD" \
  -v app_pw="$DB_APP_PASSWORD" \
  -v platform_pw="$DB_PLATFORM_PASSWORD" <<'SQL'
CREATE ROLE owner_user LOGIN PASSWORD :'owner_pw';
CREATE ROLE app_user LOGIN PASSWORD :'app_pw' NOSUPERUSER NOBYPASSRLS;
CREATE ROLE platform_user LOGIN PASSWORD :'platform_pw' NOSUPERUSER BYPASSRLS;

GRANT ALL ON DATABASE :"db" TO owner_user;
ALTER SCHEMA public OWNER TO owner_user;
GRANT USAGE ON SCHEMA public TO app_user, platform_user;

ALTER DEFAULT PRIVILEGES FOR ROLE owner_user IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO app_user, platform_user;
ALTER DEFAULT PRIVILEGES FOR ROLE owner_user IN SCHEMA public
  GRANT USAGE, SELECT ON SEQUENCES TO app_user, platform_user;
SQL
