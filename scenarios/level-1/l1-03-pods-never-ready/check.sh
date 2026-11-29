#!/usr/bin/env bash
set -uo pipefail

# shellcheck source=../../../lib/check.sh
source "$LAB_ROOT/lib/check.sh"

api_has_readiness_probe() {
  local probe
  probe=$(kubectl -n payments get deployment api \
    -o 'jsonpath={.spec.template.spec.containers[?(@.name=="api")].readinessProbe}') || return 1
  [[ -n $probe ]]
}

api_has_ready_endpoints() {
  local endpoints
  kubectl -n payments get service api -o name >/dev/null || return 1
  endpoints=$(kubectl -n payments get endpointslices -l kubernetes.io/service-name=api \
    -o 'go-template={{range .items}}{{range .endpoints}}{{if or (eq .conditions.ready nil) .conditions.ready}}{{range .addresses}}{{.}}{{" "}}{{end}}{{end}}{{end}}{{end}}') || return 1
  [[ -n $endpoints ]]
}

expect 'Deployment api has 2 desired and 2 Ready replicas' jsonpath_equals '2/2' \
  -n payments get deployment api -o 'jsonpath={.spec.replicas}/{.status.readyReplicas}'
expect 'Container api has a readiness probe' api_has_readiness_probe
expect 'Service api has ready endpoints' api_has_ready_endpoints
finish
