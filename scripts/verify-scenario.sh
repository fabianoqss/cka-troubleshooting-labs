#!/usr/bin/env bash
set -euo pipefail

LAB_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly LAB_ROOT
readonly LAB="$LAB_ROOT/bin/lab"
readonly REQUIRED_FILES=(TASK.md SOLUTION.md setup.sh check.sh solve.sh)

[[ $# -eq 1 ]] || { echo "Usage: $0 <scenario-id>" >&2; exit 1; }
dir="$(find "$LAB_ROOT/scenarios" -mindepth 2 -maxdepth 2 -type d -name "$1")"
[[ -n "$dir" ]] || { echo "Scenario not found: $1" >&2; exit 1; }
id="${dir##*/}"

step() { printf '\n==> [%s] %s\n' "$id" "$1"; }

step "structure"
for file in "${REQUIRED_FILES[@]}"; do
  [[ -s "$dir/$file" ]] || { echo "Missing or empty: $file" >&2; exit 1; }
done

step "start"
"$LAB" start "$id"

step "check must fail on the broken cluster"
if "$LAB" check "$id"; then
  echo "check.sh passed before any fix: the scenario is not broken" >&2
  exit 1
fi

step "apply reference solution"
env SCENARIO_ID="$id" SCENARIO_LABEL="cka-lab/scenario" LAB_ROOT="$LAB_ROOT" bash "$dir/solve.sh"

step "check must pass after the fix"
"$LAB" check "$id"

step "reset"
"$LAB" reset "$id"
if kubectl get namespace -l "cka-lab/scenario=$id" -o name | grep -q .; then
  echo "reset left namespaces behind" >&2
  exit 1
fi

step "OK"
