#!/usr/bin/env bash
# Sourced by the two helpers; all installation stays inside a GitHub Codespace.
if [[ "${CODESPACES:-}" != "true" ]]; then
  printf '%s\n' 'Run this helper inside GitHub Codespaces, not on your Mac.' >&2
  return 1
fi

RC_WORKSPACE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$RC_WORKSPACE_ROOT"
if [[ ! -f package.json || ! -f apps/meteor/.meteor/release ]]; then
  printf '%s\n' 'These helpers must be inside the Rocket.Chat repository.' >&2
  return 1
fi

RC_NVM_SCRIPT="${NVM_DIR:-/usr/local/share/nvm}/nvm.sh"
if [[ ! -s "$RC_NVM_SCRIPT" ]]; then
  printf '%s\n' 'The Codespaces universal image did not provide nvm at the expected path.' >&2
  return 1
fi
# nvm is sourced with nounset disabled because its initialization uses unset vars.
set +u
source "$RC_NVM_SCRIPT"
set -u

RC_NODE_PIN="$(node -p 'require("./package.json").volta.node')"
RC_PACKAGE_MANAGER="$(node -p 'require("./package.json").packageManager')"
RC_METEOR_PIN="$(sed 's/^METEOR@//' apps/meteor/.meteor/release | tr -d '\r\n')"
if [[ ! "$RC_NODE_PIN" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ || ! "$RC_PACKAGE_MANAGER" =~ ^yarn@[0-9]+\.[0-9]+\.[0-9]+$ || ! "$RC_METEOR_PIN" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  printf '%s\n' 'Expected exact Node, Yarn and Meteor versions in the checkout.' >&2
  return 1
fi
export PATH="$HOME/.meteor:$PATH"
