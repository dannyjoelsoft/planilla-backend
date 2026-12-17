#!/bin/sh
set -e
i=0
until ./node_modules/.bin/prisma migrate deploy; do
  i=$((i + 1))
  if [ "$i" -gt 30 ]; then
    echo "No se pudo aplicar las migraciones."
    exit 1
  fi
  echo "Esperando SQL Server..."
  sleep 2
done
node prisma/seed.js
exec node dist/main.js
