#!/usr/bin/env bash

CHECK_FAILURES=0

expect() {
  local description="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    printf 'PASS  %s\n' "$description"
  else
    printf 'FAIL  %s\n' "$description"
    CHECK_FAILURES=$((CHECK_FAILURES + 1))
  fi
}

jsonpath_equals() {
  local expected="$1"
  shift
  [[ "$(kubectl "$@")" == "$expected" ]]
}

finish() {
  echo
  if ((CHECK_FAILURES == 0)); then
    echo "Result: PASSED"
    return 0
  fi
  echo "Result: FAILED ($CHECK_FAILURES check(s) failing)"
  return 1
}
