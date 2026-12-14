#!/bin/bash
set -euo pipefail

CONTAINER=sqlserver
PASSWORD='Mssql2022!'
SQLCMD=/opt/mssql-tools18/bin/sqlcmd
ZIP="${1:-$HOME/Downloads/sql-ex.zip}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

unzip -o "$ZIP" -d "$TMP" >/dev/null

docker cp "$TMP/sql-ex.sql" "$CONTAINER:/tmp/sql-ex.sql"
docker exec -i "$CONTAINER" "$SQLCMD" -S localhost -U sa -P "$PASSWORD" -C -i /tmp/sql-ex.sql

echo '>>> Проверка:'
docker exec -i "$CONTAINER" "$SQLCMD" -S localhost -U sa -P "$PASSWORD" -C -Q "SET NOCOUNT ON;
SELECT t.name AS table_name, SUM(p.rows) AS row_count
FROM [sql-ex].sys.tables t
JOIN [sql-ex].sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0,1)
GROUP BY t.name
ORDER BY t.name;"
