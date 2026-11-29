#!/usr/bin/env bash
set -euo pipefail

kubectl -n analytics set resources deployment/reporting -c reporting --requests=memory=128Mi
kubectl -n analytics rollout status deployment/reporting --timeout=120s
