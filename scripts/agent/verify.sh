#!/usr/bin/env bash
# The single answer to "is this change good?". Used by humans, the agent and CI.
# Needs an org logged in under the alias in $SF_TARGET_ORG (default: pilot).
# It only validates: the code is compiled and tested in the org, then rolled back.
set -euo pipefail
ORG="${SF_TARGET_ORG:-pilot}"

echo "==> Pilot test classes"
TESTS=$(ls force-app/main/default/classes/Pilot*Test.cls | xargs -n1 basename | sed 's/\.cls$//' | paste -sd, -)
echo "$TESTS"

echo "==> Validate against the org (saves nothing)"
sf project deploy validate --source-dir force-app \
  --test-level RunSpecifiedTests --tests "$TESTS" \
  --coverage-formatters text-summary \
  -o "$ORG" --wait 30

echo "VERIFY: PASS"
