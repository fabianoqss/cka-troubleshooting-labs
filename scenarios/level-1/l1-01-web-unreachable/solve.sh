#!/usr/bin/env bash
set -euo pipefail

kubectl -n shop patch service storefront --type=merge -p '{"spec":{"selector":{"app":"store-front"}}}'

timeout 120s bash -euo pipefail <<'WAIT'
until [[ $(kubectl -n shop get endpointslices -l kubernetes.io/service-name=storefront \
  -o 'jsonpath={.items[*].endpoints[?(@.conditions.ready==true)].conditions.ready}') == "true true" ]]; do
  sleep 1
done
WAIT
