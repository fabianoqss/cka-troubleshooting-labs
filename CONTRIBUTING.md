# Contributing

## Scenario contract

Each scenario lives in `scenarios/level-<n>/<id>/`, where `<id>` is `l<level>-<number>-<symptom>`,
for example `l1-01-web-unreachable`. The id describes the **symptom**, never the cause.

| File | Purpose |
|------|---------|
| `TASK.md` | Exam-style task. First line is `# <title>`. States the symptom, the namespace and the expected end state. Never names the cause. |
| `setup.sh` | Creates the broken state and waits until the fault is observable. |
| `check.sh` | Grades the fix. Sources `"$LAB_ROOT/lib/check.sh"`, calls `expect` per criterion and ends with `finish`. |
| `solve.sh` | Reference fix, used by CI. Waits until the fixed state is reached (rollouts, pod readiness). |
| `SOLUTION.md` | Diagnosis walkthrough: commands used to find the cause, the fix, and the lesson. |

Scripts receive `SCENARIO_ID`, `SCENARIO_LABEL` and `LAB_ROOT` as environment variables.

## Rules

- `setup.sh`, `check.sh` and `solve.sh` start with `#!/usr/bin/env bash` and `set -euo pipefail` (graders use `set -uo pipefail`, because failing checks are expected).
- Every namespace a scenario creates carries the label `"$SCENARIO_LABEL=$SCENARIO_ID"`. Cluster-scoped objects carry the same label. `bin/lab reset` deletes by this label.
- Use namespaced resources inside scenario namespaces only. Never modify `kube-system` or pre-existing objects in level 1.
- Pin image tags (no `latest`) and prefer small public images (`nginx`, `httpd`, `busybox`, `redis`).
- Graders check the **end state**, not the method, so any valid fix passes. They must not depend on timing: `solve.sh` waits, `check.sh` does not.
- Graders must fail on the freshly broken cluster and pass after `solve.sh`. Verify with `scripts/verify-scenario.sh <id>`.
- Code must pass `shellcheck`. No code comments: explanations belong in `SOLUTION.md`.
