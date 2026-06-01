#!/bin/bash

set -e

DB_NAME="pagiladb"
DB_USER="postgres"
DB_HOST="localhost"
DB_PORT="5432"
SCHEMA_NAME="pagila"

echo "Baixando Pagila..."

curl -L -o pagila-schema.sql \
  https://raw.githubusercontent.com/devrimgunduz/pagila/master/pagila-schema.sql

curl -L -o pagila-data.sql \
  https://raw.githubusercontent.com/devrimgunduz/pagila/master/pagila-data.sql

echo "Criando schema ${SCHEMA_NAME}..."

psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" -v ON_ERROR_STOP=1 <<SQL
CREATE SCHEMA IF NOT EXISTS ${SCHEMA_NAME};
SQL

echo "Ajustando scripts para usar o schema ${SCHEMA_NAME}..."

cp pagila-schema.sql pagila-schema-local.sql
cp pagila-data.sql pagila-data-local.sql

sed -i \
  -e "s/SET search_path = public, pg_catalog;/SET search_path = ${SCHEMA_NAME}, pg_catalog;/g" \
  -e "s/Schema: public/Schema: ${SCHEMA_NAME}/g" \
  -e "s/public\./${SCHEMA_NAME}./g" \
  pagila-schema-local.sql

sed -i \
  -e "s/SET search_path = public, pg_catalog;/SET search_path = ${SCHEMA_NAME}, pg_catalog;/g" \
  -e "s/public\./${SCHEMA_NAME}./g" \
  pagila-data-local.sql

echo "Carregando estrutura..."

psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" -v ON_ERROR_STOP=1 \
  -f pagila-schema-local.sql

echo "Carregando dados..."

psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" -v ON_ERROR_STOP=1 \
  -f pagila-data-local.sql

echo "Finalizado com sucesso!"
echo "Consulte usando:"
echo "SELECT * FROM ${SCHEMA_NAME}.film LIMIT 10;"
