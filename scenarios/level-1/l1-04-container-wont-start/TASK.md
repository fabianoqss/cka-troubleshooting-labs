# Container Fails to Start

The `notifier` Deployment in namespace `messaging` was just deployed, but its pod never starts its container.
The SMTP server it must use, `smtp.example.internal`, is already configured in ConfigMap `notifier-config`.

Investigate and fix the issue so that:

- Deployment `notifier` in namespace `messaging` has `1` ready replica.
- The container environment variable `SMTP_HOST` is still sourced from ConfigMap `notifier-config` (do not hardcode the value) and resolves to `smtp.example.internal`.
