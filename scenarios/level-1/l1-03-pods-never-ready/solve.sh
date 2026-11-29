#!/usr/bin/env bash
set -euo pipefail

kubectl -n payments patch deployment api --type=strategic \
  -p '{"spec":{"template":{"spec":{"containers":[{"name":"api","readinessProbe":{"httpGet":{"port":80}}}]}}}}'
kubectl -n payments rollout status deployment/api --timeout=120s

timeout 120s bash -euo pipefail <<'WAIT'
until [[ $(kubectl -n payments get endpointslices -l kubernetes.io/service-name=api \
  -o 'jsonpath={.items[*].endpoints[?(@.conditions.ready==true)].conditions.ready}') == "true true" ]]; do
  sleep 1
done
WAIT
