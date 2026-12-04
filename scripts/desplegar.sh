#!/usr/bin/env bash
# Despliega backend (API + DynamoDB + hosting) y sube la web elegida.
# Uso: ./scripts/desplegar.sh [carpeta-de-la-web]
#   ./scripts/desplegar.sh                  -> sube frontend-ventana
#   ./scripts/desplegar.sh frontend         -> sube la web "Manifiesto"
#   USAR_CLOUDFRONT=no ./scripts/desplegar.sh   -> plan B sin CloudFront
set -euo pipefail

cd "$(dirname "$0")/.."

WEB_DIR="${1:-frontend-ventana}"
STACK="sea-web"
REGION="eu-west-1"
USAR_CLOUDFRONT="${USAR_CLOUDFRONT:-si}"

paso() { printf '\n\033[1m==> %s\033[0m\n' "$1"; }
error() { printf '\n\033[31mERROR: %s\033[0m\n' "$1" >&2; exit 1; }

[ -f "$WEB_DIR/index.html" ] || error "No encuentro $WEB_DIR/index.html"
command -v aws >/dev/null || error "Falta la AWS CLI. Instálala con: brew install awscli"
command -v sam >/dev/null || error "Falta SAM CLI. Instálala con: brew install aws-sam-cli"

paso "Comprobando tus credenciales de AWS"
aws sts get-caller-identity --query Account --output text >/dev/null 2>&1 \
  || error "AWS no te reconoce. Ejecuta 'aws configure' (paso 3 del README)."
echo "OK, cuenta $(aws sts get-caller-identity --query Account --output text)"

paso "Construyendo el backend"
(cd backend && sam build)

paso "Desplegando en AWS (la primera vez tarda 5-10 minutos por CloudFront)"
(cd backend && sam deploy --parameter-overrides "UsarCloudFront=$USAR_CLOUDFRONT")

salida() {
  aws cloudformation describe-stacks --stack-name "$STACK" --region "$REGION" \
    --query "Stacks[0].Outputs[?OutputKey=='$1'].OutputValue" --output text
}
API_URL="$(salida ApiUrl)"
BUCKET="$(salida WebBucketName)"
WEB_URL="$(salida WebUrl)"

paso "Conectando la web con la API"
printf '// Generado por scripts/desplegar.sh\nwindow.SEA_API_URL = "%s";\n' "$API_URL" > "$WEB_DIR/config.js"
echo "API: $API_URL"

paso "Subiendo $WEB_DIR a S3"
aws s3 sync "$WEB_DIR" "s3://$BUCKET" --delete --exclude ".DS_Store" --region "$REGION"

printf '\n\033[32mListo. Tu web está en:\033[0m\n\n    %s\n\n' "$WEB_URL"
echo "Si la lista de clubs sale vacía, ejecuta: ./scripts/cargar-datos.sh"
