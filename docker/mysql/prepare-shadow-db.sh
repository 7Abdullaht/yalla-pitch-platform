#!/bin/sh
set -eu

# Run inside the local MySQL container. This works with an existing volume too.
: "${MYSQL_DATABASE:?MYSQL_DATABASE is required}"
: "${MYSQL_USER:?MYSQL_USER is required}"
: "${MYSQL_ROOT_PASSWORD:?MYSQL_ROOT_PASSWORD is required}"

# Restrict names before interpolating them into SQL identifiers/account names.
case "$MYSQL_DATABASE" in *[!a-zA-Z0-9_]*|'') echo 'Invalid database name' >&2; exit 1;; esac
case "$MYSQL_USER" in *[!a-zA-Z0-9_]*|'') echo 'Invalid application user name' >&2; exit 1;; esac
if [ "${#MYSQL_DATABASE}" -gt 57 ]; then
  echo 'Database name is too long for the _shadow suffix' >&2
  exit 1
fi

shadow_database="${MYSQL_DATABASE}_shadow"
# MySQL database-level GRANT treats underscores as wildcards; escape them.
grant_database=$(printf '%s' "$shadow_database" | sed 's/_/\\_/g')

mysql --protocol=socket --user=root --password="$MYSQL_ROOT_PASSWORD" <<SQL
CREATE DATABASE IF NOT EXISTS \`$shadow_database\`;
GRANT ALL PRIVILEGES ON \`$grant_database\`.* TO '$MYSQL_USER'@'%';
SQL

printf 'Shadow database ready: %s\n' "$shadow_database"
