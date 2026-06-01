#!/bin/bash

set -e

DB_NAME="seu_banco_local"
DB_USER="postgres"
DB_HOST="localhost"
DB_PORT="5432"

echo "Baixando Pagila..."

curl -L -o pagila-schema.sql \
  https://raw.githubusercontent.com/devrimgunduz/pagila/master/pagila-schema.sql

curl -L -o pagila-data.sql \
  https://raw.githubusercontent.com/devrimgunduz/pagila/master/pagila-data.sql

echo "Carregando estrutura..."

psql \
  -h "$DB_HOST" \
  -p "$DB_PORT" \
  -U "$DB_USER" \
  -d "$DB_NAME" \
  -v ON_ERROR_STOP=1 \
  -f pagila-schema.sql

echo "Carregando dados..."

psql \
  -h "$DB_HOST" \
  -p "$DB_PORT" \
  -U "$DB_USER" \
  -d "$DB_NAME" \
  -v ON_ERROR_STOP=1 \
  -f pagila-data.sql

echo "Carga concluída com sucesso!"
