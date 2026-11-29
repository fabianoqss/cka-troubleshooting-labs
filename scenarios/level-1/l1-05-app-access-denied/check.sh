#!/usr/bin/env bash
set -uo pipefail

# shellcheck source=../../../lib/check.sh
source "$LAB_ROOT/lib/check.sh"

cannot_i() {
  [[ "$(kubectl auth can-i "$@" 2>/dev/null || true)" == "no" ]]
}

expect "ServiceAccount pod-reader can get pods in monitoring" \
  kubectl auth can-i get pods -n monitoring --as=system:serviceaccount:monitoring:pod-reader

expect "ServiceAccount pod-reader can list pods in monitoring" \
  kubectl auth can-i list pods -n monitoring --as=system:serviceaccount:monitoring:pod-reader

expect "ServiceAccount pod-reader can watch pods in monitoring" \
  kubectl auth can-i watch pods -n monitoring --as=system:serviceaccount:monitoring:pod-reader

expect "ServiceAccount pod-reader cannot delete pods in monitoring" \
  cannot_i delete pods -n monitoring --as=system:serviceaccount:monitoring:pod-reader

expect "ServiceAccount pod-reader cannot list secrets in monitoring" \
  cannot_i list secrets -n monitoring --as=system:serviceaccount:monitoring:pod-reader

finish
