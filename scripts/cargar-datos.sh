#!/usr/bin/env bash
# Sustituye el contenido de la tabla DynamoDB por los clubs y eventos de datos.js.
# Uso: ./scripts/cargar-datos.sh [ruta-a-datos.js]
set -euo pipefail

cd "$(dirname "$0")/.."

DATA_FILE="${1:-frontend-ventana/datos.js}"
STACK="sea-web"
REGION="eu-west-1"

[ -f "$DATA_FILE" ] || { echo "No encuentro $DATA_FILE" >&2; exit 1; }
command -v node >/dev/null || { echo "Falta Node.js. Instálalo con: brew install node" >&2; exit 1; }

TABLE="$(aws cloudformation describe-stacks --stack-name "$STACK" --region "$REGION" \
  --query "Stacks[0].Outputs[?OutputKey=='TableName'].OutputValue" --output text)"
[ -n "$TABLE" ] && [ "$TABLE" != "None" ] || { echo "No encuentro la tabla. ¿Has ejecutado ./scripts/desplegar.sh?" >&2; exit 1; }
echo "Tabla: $TABLE"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

aws dynamodb scan --table-name "$TABLE" --region "$REGION" \
  --projection-expression "PK, SK" --output json > "$TMP/actual.json"

node - "$PWD/$DATA_FILE" "$TABLE" "$TMP" <<'NODE'
const fs = require('fs');
const [dataFile, table, outDir] = process.argv.slice(2);

globalThis.window = {};
require(dataFile);
const { clubs = [], eventos = [] } = window.SEA_DATOS_EJEMPLO || {};

const toPut = (prefix, { id, ...rest }) => {
  if (!id) throw new Error(`Falta "id" en: ${JSON.stringify(rest)}`);
  const Item = { PK: { S: prefix + id }, SK: { S: 'INFO' } };
  for (const [key, value] of Object.entries(rest)) {
    if (value !== undefined && value !== null && value !== '') Item[key] = { S: String(value) };
  }
  return { PutRequest: { Item } };
};

const existing = JSON.parse(fs.readFileSync(`${outDir}/actual.json`, 'utf8')).Items || [];
const deletes = existing.map(({ PK, SK }) => ({ DeleteRequest: { Key: { PK, SK } } }));
const puts = [...clubs.map(c => toPut('CLUB#', c)), ...eventos.map(e => toPut('EVENTO#', e))];

const write = (requests, name) => {
  for (let i = 0; i < requests.length; i += 25) {
    fs.writeFileSync(`${outDir}/${name}-${String(i).padStart(4, '0')}.json`,
      JSON.stringify({ [table]: requests.slice(i, i + 25) }));
  }
};
write(deletes, '1-borrar');
write(puts, '2-crear');
console.log(`Borrando ${deletes.length} elementos antiguos y cargando ${clubs.length} clubs y ${eventos.length} eventos...`);
NODE

for f in "$TMP"/1-borrar-*.json "$TMP"/2-crear-*.json; do
  [ -e "$f" ] || continue
  aws dynamodb batch-write-item --region "$REGION" --request-items "file://$f" --output text >/dev/null
done

echo "Hecho. Recarga la web para ver los datos."
