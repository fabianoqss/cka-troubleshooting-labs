# Application Access Denied

A monitoring component running as ServiceAccount `pod-reader` in namespace `monitoring` is receiving authorization errors when trying to list Pods in the namespace.

Investigate and fix the RBAC configuration so that:

- ServiceAccount `pod-reader` can `get`, `list`, and `watch` `pods` in namespace `monitoring`.
- Least privilege is preserved: ServiceAccount `pod-reader` must NOT be able to `delete` `pods` or `list` `secrets` in namespace `monitoring`.
