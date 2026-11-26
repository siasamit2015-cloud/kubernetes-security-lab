# Security Checks

Run `./scripts/verify-lab.sh` against a running Minikube cluster to confirm:

- the `phase3-app` Deployment is ready and runs as non-root (`uid=1000`)
- the `allow-frontend-to-phase3-app` NetworkPolicy exists
- RBAC allows and denies exactly what the least-privilege design intends

The full list of positive and negative test cases is in [`docs/test-plan.md`](../docs/test-plan.md).
