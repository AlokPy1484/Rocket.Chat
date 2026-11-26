#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/environment.sh"
nvm use "$RC_NODE_PIN"

: "${CODESPACE_NAME:?GitHub did not provide CODESPACE_NAME}"
RC_FORWARDING_DOMAIN="${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-app.github.dev}"
RC_PREVIEW_HOST="$CODESPACE_NAME-3000.$RC_FORWARDING_DOMAIN"
export ROOT_URL="https://$RC_PREVIEW_HOST"
export RC_DEV_ALLOWED_HOSTS="$RC_PREVIEW_HOST"
export PORT=3000
export METEOR_PORT=3100
export BIND_IP=0.0.0.0
export TURBO_CONCURRENCY="${TURBO_CONCURRENCY:-2}"
if [[ -z "${NODE_OPTIONS:-}" ]]; then
  export NODE_OPTIONS=--max-old-space-size=4096
fi

printf 'Rocket.Chat preview: %s\n' "$ROOT_URL"
printf '%s\n' 'Use Ports > 3000 > Open in Browser. Confirm its visibility is Private.'
exec yarn workspace @rocket.chat/meteor dev
