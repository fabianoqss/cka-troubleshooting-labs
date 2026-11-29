#!/usr/bin/env bash
set -uo pipefail

# shellcheck source=../../../lib/check.sh
source "$LAB_ROOT/lib/check.sh"

readonly READY_ENDPOINT_IPS='{{range .items}}{{range .endpoints}}{{if or (eq .conditions.ready nil) .conditions.ready}}{{range .addresses}}{{.}}{{"\n"}}{{end}}{{end}}{{end}}{{end}}'

service_exposes_tcp_80() {
  kubectl -n shop get service storefront -o 'jsonpath={range .spec.ports[*]}{.port}/{.protocol}{"\n"}{end}' | grep -Fxq '80/TCP'
}

endpoints_are_storefront_pods() {
  local selector endpoint_ips pod_ips
  # shellcheck disable=SC2016
  selector="$(kubectl -n shop get deployment storefront -o go-template='{{range $k, $v := .spec.selector.matchLabels}}{{$k}}={{$v}},{{end}}')"
  endpoint_ips="$(kubectl -n shop get endpointslices -l kubernetes.io/service-name=storefront -o go-template="$READY_ENDPOINT_IPS" | sort -u)"
  pod_ips="$(kubectl -n shop get pods -l "${selector%,}" -o jsonpath='{range .items[*]}{.status.podIP}{"\n"}{end}' | sort -u)"
  [[ -n "$endpoint_ips" ]] && [[ -z "$(comm -23 <(echo "$endpoint_ips") <(echo "$pod_ips"))" ]]
}

expect "Service storefront exposes TCP port 80" service_exposes_tcp_80
expect "Deployment storefront has 2 desired and 2 Ready replicas" \
  jsonpath_equals "2/2" -n shop get deployment storefront -o 'jsonpath={.spec.replicas}/{.status.readyReplicas}'
expect "Service storefront has ready endpoints backed only by storefront Pods" endpoints_are_storefront_pods

finish
