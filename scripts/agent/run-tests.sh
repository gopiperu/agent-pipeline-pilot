#!/usr/bin/env bash
# Usage: ./scripts/agent/run-tests.sh PilotSomethingTest
# Validates the project and runs only the named test class. Saves nothing.
set -euo pipefail
ORG="${SF_TARGET_ORG:-pilot}"
CLASS="${1:?test class name}"
[[ "$CLASS" =~ ^Pilot[A-Za-z0-9_]*Test$ ]] || { echo "Only Pilot*Test classes"; exit 2; }
sf project deploy validate --source-dir force-app \
  --test-level RunSpecifiedTests --tests "$CLASS" -o "$ORG" --wait 30
