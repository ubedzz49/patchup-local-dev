#!/bin/sh
# one schema and one login role per service; each role can only use its own schema
set -eu
for pair in identity:identity cases:case payments:payment meetings:meeting notify:notify; do
  schema="${pair%%:*}"; svc="${pair##*:}"
  role="patchup_${svc}"
  pw_var="DB_PASSWORD_$(echo "$svc" | tr a-z A-Z)"
  pw=$(eval echo "\$$pw_var")
  psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" <<SQL
CREATE ROLE ${role} LOGIN PASSWORD '${pw}';
CREATE SCHEMA ${schema} AUTHORIZATION ${role};
REVOKE ALL ON SCHEMA public FROM ${role};
ALTER ROLE ${role} SET search_path = ${schema};
SQL
done
psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "REVOKE CREATE ON SCHEMA public FROM PUBLIC;"
