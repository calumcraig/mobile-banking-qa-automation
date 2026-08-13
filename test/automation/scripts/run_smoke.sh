#!/usr/bin/env bash
set -e
cd "$(dirname "$0")/.."
source config/.env
maestro test -e PIN="$PIN" tests/smoke.yml
