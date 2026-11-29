#!/usr/bin/env bash
set -uo pipefail

# shellcheck source=../../../lib/check.sh
source "$LAB_ROOT/lib/check.sh"

readonly SMTP_HOST_REF='{.spec.template.spec.containers[0].env[?(@.name=="SMTP_HOST")].valueFrom.configMapKeyRef'

smtp_host_resolves_to() {
  local expected="$1" key
  key="$(kubectl get deployment notifier -n messaging -o jsonpath="${SMTP_HOST_REF}.key}")"
  [[ -n "$key" ]] || return 1
  [[ "$(kubectl get configmap notifier-config -n messaging -o go-template="{{index .data \"$key\"}}")" == "$expected" ]]
}

expect "deployment notifier has 1 ready replica" \
  jsonpath_equals "1" get deployment notifier -n messaging -o jsonpath='{.status.readyReplicas}'

expect "SMTP_HOST is still sourced from ConfigMap notifier-config" \
  jsonpath_equals "notifier-config" get deployment notifier -n messaging -o jsonpath="${SMTP_HOST_REF}.name}"

expect "SMTP_HOST resolves to smtp.example.internal" \
  smtp_host_resolves_to "smtp.example.internal"

finish
