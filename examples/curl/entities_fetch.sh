#!/usr/bin/env bash
set -euo pipefail

# Fetch/refresh assets and (optionally) transactions via Wealth Reader /entities/
#
# Required env vars:
#   API_KEY        -> your Wealth Reader api_key
#   ENTITY_CODE    -> entity identifier (e.g. caixabank)
#   TOKEN          -> custodied credential token (e.g. MOCKDATA for mock)
#
# Optional env vars:
#   PRODUCT_TYPES          -> comma-separated list (e.g. accounts,portfolios)
#   DATE_FROM              -> YYYY-MM-DD (transactions from this date)
#   DATE_TO                -> YYYY-MM-DD (only applies for some products like loan/confirming)
#   ONLY_BALANCES          -> true|false  (default false)
#   REQUIRED_PRODUCTS_SCHEMA -> advanced schema string (if used)
#   ADD_PDF_FROM_UUIDS      -> comma-separated tx uuids
#   BASE_URL                -> (default: https://api.wealthreader.com)
#
# Usage (mock):
#   API_KEY="12345678" ENTITY_CODE="caixabank" TOKEN="MOCKDATA" \
#   PRODUCT_TYPES="accounts,portfolios" DATE_FROM="2024-01-01" \
#   ./entities_fetch.sh

: "${API_KEY:?Missing API_KEY}"
: "${ENTITY_CODE:?Missing ENTITY_CODE}"
: "${TOKEN:?Missing TOKEN}"

PRODUCT_TYPES="${PRODUCT_TYPES:-}"
DATE_FROM="${DATE_FROM:-}"
DATE_TO="${DATE_TO:-}"
ONLY_BALANCES="${ONLY_BALANCES:-false}"
REQUIRED_PRODUCTS_SCHEMA="${REQUIRED_PRODUCTS_SCHEMA:-}"
ADD_PDF_FROM_UUIDS="${ADD_PDF_FROM_UUIDS:-}"
BASE_URL="${BASE_URL:-https://api.wealthreader.com}"

echo "Calling /entities/..."
echo "  BASE_URL     = ${BASE_URL}"
echo "  ENTITY_CODE  = ${ENTITY_CODE}"
echo "  TOKEN        = (hidden)"
echo "  PRODUCT_TYPES= ${PRODUCT_TYPES:-<not set>}"
echo "  DATE_FROM    = ${DATE_FROM:-<not set>}"
echo "  ONLY_BALANCES= ${ONLY_BALANCES}"
echo

# Build curl args progressively (keeps optional params truly optional)
curl_args=(
  --fail --show-error --location "${BASE_URL}/entities/"
  --header "Content-Type: application/x-www-form-urlencoded"
  --data-urlencode "api_key=${API_KEY}"
  --data-urlencode "code=${ENTITY_CODE}"
  --data-urlencode "token=${TOKEN}"
  --data-urlencode "only_balances=${ONLY_BALANCES}"
)

if [[ -n "${PRODUCT_TYPES}" ]]; then
  curl_args+=( --data-urlencode "product_types=${PRODUCT_TYPES}" )
fi
if [[ -n "${DATE_FROM}" ]]; then
  curl_args+=( --data-urlencode "date_from=${DATE_FROM}" )
fi
if [[ -n "${DATE_TO}" ]]; then
  curl_args+=( --data-urlencode "date_to=${DATE_TO}" )
fi
if [[ -n "${REQUIRED_PRODUCTS_SCHEMA}" ]]; then
  curl_args+=( --data-urlencode "required_products_schema=${REQUIRED_PRODUCTS_SCHEMA}" )
fi
if [[ -n "${ADD_PDF_FROM_UUIDS}" ]]; then
  curl_args+=( --data-urlencode "add_pdf_from_uuids=${ADD_PDF_FROM_UUIDS}" )
fi

curl "${curl_args[@]}"

echo
echo "Done."
