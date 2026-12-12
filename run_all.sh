#!/usr/bin/env bash
# Usage: ./run_all.sh [mysql-user]   (will prompt for password)
set -e
USER=${1:-root}
for f in sql/01_schema.sql sql/02_seed_data.sql sql/03_views.sql \
         sql/04_procedures_functions.sql sql/05_triggers.sql; do
  echo ">> Running $f"
  mysql -u "$USER" -p < "$f"
done
echo "Done. Now try: mysql -u $USER -p shopsphere < sql/06_analytics_queries.sql"
