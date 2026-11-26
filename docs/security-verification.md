
# Security Verification & Risk Assessment

## 1. Purpose

This document describes the security controls implemented in the Kubernetes Security Lab and summarizes the verification activities performed.

The objective is to evaluate whether the implemented controls reduce unnecessary access, restrict network communication, and limit container privileges.

The document also identifies remaining risks and possible improvements.

## 2. Test Environment

The verification activities were performed in a local Kubernetes environment using Minikube.

The environment includes:

- Windows 11
- WSL 2 with Ubuntu
- Docker Desktop
- Minikube with two cluster profiles:
  - `minikube`: Original cluster used for earlier RBAC and Secret verification.
  - `minikube-calico`: Separate cluster using Calico CNI for NetworkPolicy enforcement testing.
- Kubernetes single-node clusters
- Python HTTP application: `phase3-app`

The application runs in the `default` namespace, while RBAC testing uses the `rbac-lab` namespace.

NetworkPolicy enforcement was specifically verified in the `minikube-calico` cluster.

## 3. Security Controls Implemented

### 3.1 Role-Based Access Control (RBAC)

A dedicated ServiceAccount named `app-reader` is configured in the `rbac-lab` namespace.

Its Role grants the following permissions on Pods:

- `get`
- `list`
- `watch`

The permissions are namespace-scoped.

This follows the principle of least privilege by limiting the ServiceAccount to the resources and operations required for the test.

### 3.2 Network Isolation

A NetworkPolicy named `allow-frontend-to-phase3-app` is configured in the `default` namespace.

The policy:

- Selects Pods labeled `app: phase3-app`.
- Restricts ingress traffic.
- Allows TCP traffic on port `8080`.
- Allows traffic from Pods labeled `role: frontend`.

NetworkPolicy enforcement depends on the Kubernetes network plugin.

### 3.3 Container Security

The application Deployment uses the following security settings:

| Security Setting | Configuration | Purpose |
|---|---|---|
| `runAsNonRoot` | `true` | Prevents root execution |
| `runAsUser` | `1000` | Specifies the application user |
| `runAsGroup` | `1000` | Specifies the application group |
| `readOnlyRootFilesystem` | `true` | Restricts writes to the root filesystem |
| `allowPrivilegeEscalation` | `false` | Prevents privilege escalation |
| `capabilities.drop` | `ALL` | Removes Linux capabilities |

These controls reduce the privileges available to the application container.

### 3.4 Secrets Management

The lab includes a Kubernetes Secret named `app-db-secret`, and its access was verified with RBAC checks.

Kubernetes Secret data is base64-encoded by default. Base64 encoding is not encryption.

Access to Secrets should therefore be restricted through RBAC and supported by appropriate encryption and secret-management controls in production environments.

## 4. Before vs. After Hardening

| Area | Before Hardening | After Hardening |
|---|---|---|
| RBAC | No dedicated least-privilege test account | `app-reader` has Pod read permissions in `rbac-lab` |
| Network Isolation | Unrestricted ingress configuration | NetworkPolicy restricts ingress to selected frontend Pods |
| Container Security | Root execution and writable root filesystem | Non-root execution and read-only root filesystem |
| Linux Capabilities | Default container capabilities | All capabilities dropped |
| Privilege Escalation | Not explicitly restricted | `allowPrivilegeEscalation: false` |
| Secrets | Access and encoding not reviewed | Secret encoding and access controls reviewed |

*The "Before Hardening" column describes Kubernetes and image defaults. It was not captured as a separate measurement before the controls were applied.*


## 5. Verification Results

The following observations have been recorded during the lab activities.

### 5.1 RBAC and Secrets

The following results were observed with `kubectl auth can-i` and re-confirmed in the `minikube-calico` cluster using `scripts/verify-lab.sh`:

| Test Area | Verification | Recorded Observation |
|---|---|---|
| RBAC | Test Pod listing with `app-reader` | Authorized Pod listing succeeded |
| RBAC | Attempt to access Secrets with `app-reader` | Access was denied |
| Secrets | Access using `secret-reader` | Access to the designated Secret succeeded |

### 5.2 NetworkPolicy Enforcement

NetworkPolicy enforcement was tested in the `minikube-calico` cluster using two client Pods.

| Test | Client Configuration | Expected Result | Actual Result |
|---|---|---|---|
| Unauthorized access | No `role=frontend` label | Connection blocked | Connection blocked (curl timeout, `--max-time 3`) |
| Authorized access | Label `role=frontend` | Connection allowed | HTTP 200 |

The tests confirmed that:

- Calico was running successfully.
- The NetworkPolicy selected Pods labeled `app=phase3-app`.
- Unauthorized ingress traffic to TCP port `8080` was blocked.
- Traffic from a Pod labeled `role=frontend` was allowed.

**Why a second cluster?** The original `minikube` cluster used the default `kindnet` CNI, which does not reliably enforce NetworkPolicy. A policy can be accepted by the API server and still have no effect. The `minikube-calico` cluster was created so that enforcement could be tested for real. Lesson learned: a NetworkPolicy is only as good as the CNI that enforces it, so enforcement must always be verified with a negative test.

### 5.3 Container Security

The following checks were run against the `phase3-app` Deployment in the `minikube-calico` cluster.

| Test Area | Verification | Observation |
|---|---|---|
| Container Security | Inspect container identity (`id`) | Container ran with UID `1000`, GID `1000` |
| Container Security | Attempt to write to root filesystem (`touch /testfile`) | Write denied: `Read-only file system` |

Both checks were repeated in the Calico cluster, so all results in this section reflect the current state of the lab.

The results are based on actual lab observations. Supporting command outputs should be retained as test evidence.


## 6. Risk Assessment

The following risks remain in the current lab environment.

### R-01: Kubernetes Secret Data Is Not Encrypted by Base64

**Risk:** Base64 encoding does not provide confidentiality.

**Potential Impact:** Sensitive values may be exposed if unauthorized users gain access to Secret data or etcd storage.

**Recommended Mitigation:**

- Enable encryption at rest for Kubernetes Secrets.
- Apply strict RBAC permissions.
- Consider an external secret-management solution.

### R-02: Single-Node Kubernetes Environment

**Risk:** The lab runs on a single Kubernetes node.

**Potential Impact:** There is no node-level redundancy or high availability. A node failure affects the entire cluster.

**Recommended Mitigation:**

- Use a multi-node environment for production workloads.
- Implement appropriate monitoring and operational controls.

### R-03: Container Image Vulnerability Scanning

**Risk:** The application image has not been confirmed as vulnerability-scanned.

**Potential Impact:** Known vulnerabilities in the base image or application dependencies may remain undetected.

**Recommended Mitigation:**

- Scan container images before deployment.
- Keep base images and dependencies updated.
- Integrate image scanning into CI/CD.

### R-04: No Admission Policy Enforcement

**Risk:** The lab does not currently demonstrate an admission controller that automatically rejects non-compliant workloads.

**Potential Impact:** Insecure workload configurations could be deployed without an automated policy check.

**Recommended Mitigation:**

- Evaluate Kyverno or OPA Gatekeeper.
- Define and enforce workload security policies.

## 7. Limitations

This verification exercise is performed in a local learning environment.

The lab does not provide:

- Production-grade high availability.
- Centralized security monitoring.
- Automated vulnerability scanning.
- Admission policy enforcement.
- Production-grade Secret encryption and management.

The results should not be interpreted as a full Kubernetes production security assessment.

## 8. Conclusion

The lab demonstrates practical implementation of several Kubernetes security controls.

These include namespace-scoped RBAC, ingress network restrictions, non-root container execution, read-only root filesystems, and restricted container privileges.

The verification activities provide practical evidence of how these controls affect application access and execution.

Further improvements could include automated image scanning, admission policy enforcement, and stronger Secret management.

## 9. Related Documentation

- [Lab Architecture](architecture.md)
- [Security Test Plan](test-plan.md)
