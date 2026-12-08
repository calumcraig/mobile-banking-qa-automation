#!/usr/bin/env bash
set -euo pipefall
cd "$(dirname "$0")/.."

if [[ -f config/.env ]]; then
  set -a
  source config/.env
  set +a
fi

: "${PIN:?PIN must be set in config/.env or environment variables}"

maestro test -e PIN="$PIN" tests/smoke.yml
