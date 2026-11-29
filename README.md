# CKA Troubleshooting Labs

Hands-on Kubernetes troubleshooting scenarios for the **Certified Kubernetes Administrator (CKA)** exam.
Troubleshooting is the heaviest exam domain (30%). Each scenario breaks something in your cluster,
gives you an exam-style task, and grades your fix automatically.

Every scenario is verified in CI on a real cluster: the break is reproduced, the grader must fail,
the reference solution is applied, and the grader must pass.

## Requirements

- A disposable practice cluster you can break (kind, minikube, k3s or kubeadm), **never production**
- `kubectl` pointing at that cluster
- `bash` 4+ and GNU coreutils (Linux, or `brew install coreutils` on macOS)

Scenarios are tested on Kubernetes v1.37 (kind, 1 control plane + 2 workers).

## Usage

```bash
git clone https://github.com/fabianoqss/cka-troubleshooting-labs.git
cd cka-troubleshooting-labs

bin/lab list
bin/lab start l1-01
bin/lab check l1-01
bin/lab reset l1-01
```

`start` resets the scenario, breaks the cluster and prints the task. Solve it with `kubectl`, as in the exam,
then run `check`. Each scenario's `SOLUTION.md` explains the diagnosis and the fix: read it only after trying.

Avoid reading `setup.sh` before solving: it reveals the fault. It is plain shell on purpose, so you can audit
what will run against your cluster.

## Levels

| Level | Scope | Cluster |
|-------|-------|---------|
| 1 | Workloads and applications: scheduling, probes, configuration, services, RBAC | Any |
| 2 | Nodes and control plane: kubelet, static pods, certificates, etcd | kubeadm-based (kind works) |

## Layout

```
bin/lab                     CLI: list, start, task, check, reset
lib/check.sh                Assertion helpers used by graders
scripts/verify-scenario.sh  End-to-end verification used by CI
scenarios/level-<n>/<id>/   One folder per scenario
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for the scenario contract.

## License

[MIT](LICENSE)
