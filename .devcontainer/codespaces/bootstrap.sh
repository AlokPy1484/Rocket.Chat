#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/environment.sh"

if ! command -v git-lfs >/dev/null 2>&1; then
  sudo apt-get update
  sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends git-lfs
fi
git lfs install --local --skip-repo

nvm install "$RC_NODE_PIN"
nvm use "$RC_NODE_PIN"
nvm alias default "$RC_NODE_PIN"

if ! command -v corepack >/dev/null 2>&1; then
  npm install --global corepack@0.34.0
fi
corepack enable
corepack install --global "$RC_PACKAGE_MANAGER"

if ! command -v meteor >/dev/null 2>&1; then
  RC_INSTALLER="$(mktemp)"
  trap 'rm -f "$RC_INSTALLER"' EXIT
  curl --fail --show-error --silent --location --retry 3 \
    "https://install.meteor.com/?release=$RC_METEOR_PIN" --output "$RC_INSTALLER"
  sh "$RC_INSTALLER"
  rm -f "$RC_INSTALLER"
  trap - EXIT
fi

printf 'Node: %s; Yarn: %s; Meteor project release: %s\n' "$(node --version)" "$(yarn --version)" "$RC_METEOR_PIN"
test "$(node --version)" = "v$RC_NODE_PIN"
test "$(yarn --version)" = "${RC_PACKAGE_MANAGER#yarn@}"
(cd apps/meteor && meteor --version)

if command -v watchman >/dev/null 2>&1; then
  printf '%s\n' 'Unususal: Watchman is installed. Check Meteor hot reload before using this environment; see docs/meteor-modern-stack.md.'
fi

yarn install --immutable
printf '\n%s\n' 'Dependencies installed. Start Rocket.Chat with: bash .devcontainer/codespaces/start.sh'
