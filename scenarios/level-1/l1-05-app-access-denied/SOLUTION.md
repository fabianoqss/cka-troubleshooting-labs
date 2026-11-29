# Solution: Application Access Denied

## Diagnosis

1. Verify the current permissions for ServiceAccount `pod-reader` in namespace `monitoring`:

   ```bash
   kubectl auth can-i list pods -n monitoring --as=system:serviceaccount:monitoring:pod-reader
   kubectl auth can-i get pods -n monitoring --as=system:serviceaccount:monitoring:pod-reader
   kubectl auth can-i watch pods -n monitoring --as=system:serviceaccount:monitoring:pod-reader
   ```

   `get` and `watch` return `yes`, while `list` returns `no`.

2. Inspect the Roles and RoleBindings in namespace `monitoring`:

   ```bash
   kubectl get role,rolebinding -n monitoring
   kubectl describe rolebinding pod-reader -n monitoring
   ```

   The RoleBinding `pod-reader` correctly binds ServiceAccount `monitoring/pod-reader` to Role `pod-reader`.

3. Inspect Role `pod-reader`:

   ```bash
   kubectl get role pod-reader -n monitoring -o yaml
   ```

   Under `rules`, `verbs` only contains `["get", "watch"]` for `pods`; `list` is missing.

## Fix

### Imperative command

Update Role `pod-reader` to include `list`:

```bash
kubectl patch role pod-reader -n monitoring --type=json -p '[{"op":"replace","path":"/rules/0/verbs","value":["get","list","watch"]}]'
```

Verify with `kubectl auth can-i`:

```bash
kubectl auth can-i list pods -n monitoring --as=system:serviceaccount:monitoring:pod-reader
```

### YAML alternative

Edit Role `pod-reader` with `kubectl edit role pod-reader -n monitoring` (or apply updated YAML) to add `list` to `verbs`:

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pod-reader
  namespace: monitoring
rules:
  - apiGroups: [""]
    resources: ["pods"]
    verbs: ["get", "list", "watch"]
```

## Why it happened

Kubernetes RBAC is deny-by-default and grants only explicitly listed verbs. Having `get` and `watch` on `pods` does not include `list`, so any client attempting to list Pods in the namespace receives a `403 Forbidden` response.

## Exam tip

Use `kubectl auth can-i <verb> <resource> -n <namespace> --as=system:serviceaccount:<namespace>:<sa>` both to reproduce an RBAC failure and to verify your fix immediately without needing to restart or exec into a Pod.
