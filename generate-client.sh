#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0 <CLIENT_ID>"
  echo "  CLIENT_ID  numeric identifier for the client (e.g. 2, 3, 10)"
  exit 1
}

[[ $# -ne 1 ]] && usage
[[ ! "$1" =~ ^[0-9]+$ ]] && { echo "Error: CLIENT_ID must be a number"; exit 1; }

CLIENT_ID="$1"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${SCRIPT_DIR}/configs/${CLIENT_ID}"
TEMPLATE="${SCRIPT_DIR}/wg0.conf.template"
ENV_FILE="${SCRIPT_DIR}/configs/.env"

if [[ -d "$CONFIG_DIR" ]]; then
  echo "⚠  Config already exists for client ${CLIENT_ID} — aborting."
  echo "   Delete ${CONFIG_DIR} first if you want to regenerate."
  exit 1
fi

if [[ ! -f "$TEMPLATE" ]]; then
  echo "Error: Template not found at ${TEMPLATE}"
  exit 1
fi

if [[ ! -f "$ENV_FILE" ]]; then
  echo "Error: .env not found at ${ENV_FILE}"
  exit 1
fi

source "$ENV_FILE"

# ── Key generation (X25519 via openssl, no wg dependency) ─────────────
PRIV_PEM=$(openssl genpkey -algorithm X25519 2>/dev/null)

PRIVATE_KEY=$(echo "$PRIV_PEM" \
  | openssl pkey -outform DER 2>/dev/null \
  | tail -c 32 \
  | base64)

PUBLIC_KEY=$(echo "$PRIV_PEM" \
  | openssl pkey -pubout -outform DER 2>/dev/null \
  | tail -c 32 \
  | base64)

# ── Generate config from template ────────────────────────────────────
mkdir -p "$CONFIG_DIR"

sed -e "s|{{CLIENT_PRIVATE_KEY}}|${PRIVATE_KEY}|g" \
    -e "s|{{CLIENT_ID}}|${CLIENT_ID}|g" \
    -e "s|{{HUB_PUBLIC_KEY}}|${HUB_PUBLIC_KEY}|g" \
    "$TEMPLATE" > "${CONFIG_DIR}/wg0.conf"

chmod 600 "${CONFIG_DIR}/wg0.conf"

echo "✅ Client ${CLIENT_ID}"
echo "   Config saved to:  ${CONFIG_DIR}/wg0.conf"
echo "   Public key:       ${PUBLIC_KEY}"
