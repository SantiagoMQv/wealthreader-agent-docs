#!/usr/bin/env bash
set -euo pipefail

# Register a domain + callback for Wealth Reader Widget integration.
#
# Required env vars:
#   API_KEY        -> your Wealth Reader api_key
#   DOMAIN         -> domain where the widget is hosted (must not be an IP and must not contain "localhost")
#   URL_CALLBACK   -> https endpoint that receives widget results
#
# Optional env vars:
#   ACCESS_TYPE    -> widget | oauth   (default: widget)
#   TOKENIZE       -> 0 | 1            (default: 1)
#   BASE_URL       -> (default: https://api.wealthreader.com)
#
# Usage:
#   API_KEY="12345678" \
#   DOMAIN="https://app.example.com" \
#   URL_CALLBACK="https://api.example.com/hooks/wealthreader" \
#   ./domains_add.sh

: "${API_KEY:?Missing API_KEY}"
: "${DOMAIN:?Missing DOMAIN}"
: "${URL_CALLBACK:?Missing URL_CALLBACK}"

ACCESS_TYPE="${ACCESS_TYPE:-widget}"
TOKENIZE="${TOKENIZE:-1}"
BASE_URL="${BASE_URL:-https://api.wealthreader.com}"

# Basic safety checks based on the integration guide constraints
if [[ "${DOMAIN}" =~ localhost ]]; then
  echo "ERROR: DOMAIN must not contain 'localhost'." >&2
  exit 2
fi
if [[ "${DOMAIN}" =~ ^https?://([0-9]{1,3}\.){3}[0-9]{1,3}(/|$) ]]; then
  echo "ERROR: DOMAIN must not be an IP address." >&2
  exit 2
fi

echo "Registering domain in Wealth Reader..."
echo "  BASE_URL    = ${BASE_URL}"
echo "  DOMAIN      = ${DOMAIN}"
echo "  URL_CALLBACK= ${URL_CALLBACK}"
echo "  ACCESS_TYPE = ${ACCESS_TYPE}"
echo "  TOKENIZE    = ${TOKENIZE}"
echo

curl --fail --show-error --location "${BASE_URL}/domains/" \
  --header "Content-Type: application/x-www-form-urlencoded" \
  --data-urlencode "method=add" \
  --data-urlencode "api_key=${API_KEY}" \
  --data-urlencode "domain=${DOMAIN}" \
  --data-urlencode "url_callback=${URL_CALLBACK}" \
  --data-urlencode "tokenize=${TOKENIZE}" \
  --data-urlencode "access_type=${ACCESS_TYPE}"

echo
echo "Done."
