#!/usr/bin/env bash
set -uo pipefail

# shellcheck source=../../../lib/check.sh
source "$LAB_ROOT/lib/check.sh"

readonly MIN_BYTES=$((32 * 1024 * 1024))
readonly MAX_BYTES=$((1024 * 1024 * 1024))

memory_request_in_range() {
  local request bytes
  request="$(kubectl -n analytics get deployment reporting \
    -o 'jsonpath={.spec.template.spec.containers[?(@.name=="reporting")].resources.requests.memory}')"
  [[ -n "$request" ]] || return 1
  bytes="$(numfmt --from=auto --round=nearest "${request/k/K}")" || return 1
  ((bytes >= MIN_BYTES && bytes <= MAX_BYTES))
}

expect "Deployment reporting has 3 desired and 3 Ready replicas" \
  jsonpath_equals "3/3" -n analytics get deployment reporting -o 'jsonpath={.spec.replicas}/{.status.readyReplicas}'
expect "Container reporting requests between 32Mi and 1Gi of memory" memory_request_in_range

finish
