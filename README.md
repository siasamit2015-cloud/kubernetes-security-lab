# Kubernetes Security Lab
<p align="center">
  <img src="Assets/security-architecture.png" alt="Security Architecture" width="550">
</p>
A hands-on project focused on building, securing, and verifying a local Kubernetes environment.

The goal is to understand how security controls can be applied to a cloud-native application, how they affect the system, and how their effectiveness can be verified through practical testing.

The lab covers Kubernetes access control, network isolation, container hardening, and secret management. It also includes positive and negative security tests to compare the environment before and after applying security controls.

## Project Objectives

- Build and understand a local Kubernetes environment.
- Deploy a container-based application.
- Apply least-privilege access using Kubernetes RBAC.
- Restrict network communication using NetworkPolicies.
- Harden containers with security contexts and restricted privileges.
- Examine Kubernetes Secrets and access permissions.
- Verify security controls through practical tests.
- Document findings, limitations, and remaining risks.

## Technology Stack

| Technology | Purpose |
|---|---|
| Windows 11 + WSL 2 | Local development environment |
| Ubuntu | Linux environment |
| Docker Desktop | Container runtime |
| Minikube | Local Kubernetes cluster |
| Calico CNI | NetworkPolicy enforcement (second cluster profile) |
| Kubernetes / kubectl | Container orchestration and cluster management |
| Python | Sample application |
| YAML | Kubernetes configuration and manifests |
| Git / GitHub | Version control and project publication |
| Visual Studio Code | Development and documentation |

## Project Phases

1. **Phase 1 – Environment Setup:** Prepared WSL 2, Ubuntu, Docker Desktop, Minikube, kubectl, Visual Studio Code, and Git.

2. **Phase 2 – Kubernetes Fundamentals:** Explored Kubernetes nodes, pods, ReplicaSets, Deployments, Services, self-healing, and declarative YAML manifests.

3. **Phase 3 – Application Deployment:** Built and deployed a lightweight Python HTTP application in the local Kubernetes cluster.

4. **Phase 4 – Kubernetes RBAC:** Created ServiceAccounts, Roles, and RoleBindings and verified permissions using `kubectl auth can-i`.

5. **Phase 5 – Network Security:** Implemented a NetworkPolicy to restrict application ingress traffic to authorized frontend pods, and verified enforcement in a Calico-based cluster.

6. **Phase 6 – Container Security:** Applied container hardening settings, including non-root execution (enforced in both the image and the manifest), read-only root filesystem, disabled privilege escalation, and dropped Linux capabilities.

7. **Phase 7 – Secrets & Security Testing:** Created and examined Kubernetes Secrets and tested access permissions using positive and negative security checks.

8. **Phase 8 – Security Verification:** Compared security configurations before and after hardening, reviewed test results, and documented remaining risks.

9. **Phase 9 – GitHub Publication:** Finalized project documentation, organized repository contents, and prepared the project for publication.

## Security Controls

The lab demonstrates several Kubernetes security mechanisms.

### Role-Based Access Control (RBAC)

- Dedicated ServiceAccounts.
- Namespace-scoped Roles and RoleBindings.
- Least-privilege permissions.
- Positive and negative authorization tests.

### Network Security

- Kubernetes NetworkPolicy.
- Ingress restrictions on application traffic.
- Selective access based on pod labels.
- Verification of allowed and blocked connections.
- Enforcement verified with a CNI that supports NetworkPolicy (Calico).

### Container Security

- Non-root container execution (`runAsNonRoot`).
- Explicit user ID (`1000`), also set with `USER` in the Dockerfile.
- Read-only root filesystem.
- Disabled privilege escalation.
- Dropped Linux capabilities.

### Secret Management

- Kubernetes Secret resources.
- Examination of Base64-encoded Secret data.
- Restricted access through RBAC.
- Verification of authorized and unauthorized access.

## Repository Structure

```text
kubernetes-security-lab/
├── app/
│   ├── server.py
│   └── Dockerfile
├── docs/
│   ├── architecture.md
│   ├── test-plan.md
│   └── security-verification.md
├── manifests/
│   ├── phase2-web.yaml
│   ├── phase3-app.yaml
│   ├── phase4-rbac.yaml
│   └── phase5-netpol.yaml
├── scripts/
│   └── verify-lab.sh
├── tests/
│   └── security-checks.md
└── README.md
```

## Reproducing the Lab

```bash
# NetworkPolicy enforcement requires a CNI that supports it
minikube start --profile=minikube-calico --driver=docker --container-runtime=containerd --kubernetes-version=v1.37.0 --cni=calico

docker build -t phase3-demo:0.1 app/
minikube -p minikube-calico image load phase3-demo:0.1

kubectl apply -f manifests/phase3-app.yaml
kubectl apply -f manifests/phase4-rbac.yaml
kubectl apply -f manifests/phase5-netpol.yaml

# Create your own test Secret (do not commit real values)
kubectl create secret generic app-db-secret \
  --from-literal=DB_USER=<user> --from-literal=DB_PASS=<password>

./scripts/verify-lab.sh
```

## Documentation

- [Lab Architecture](docs/architecture.md)
- [Security Test Plan & Results](docs/test-plan.md)
- [Security Verification & Risk Assessment](docs/security-verification.md)

## Verification Approach

Security controls are evaluated using both positive and negative tests.

Examples include:

- Verifying that an authorized ServiceAccount can list pods.
- Verifying that an unauthorized ServiceAccount cannot access Secrets.
- Confirming that network traffic from unauthorized pods is blocked.
- Confirming that authorized frontend traffic can reach the application.
- Verifying that the application runs as a non-root user.
- Confirming that writes to the container root filesystem are denied.

Test results and observations are documented in the `docs/` directory. A quick check of the main controls can be run with `scripts/verify-lab.sh`.

## Scope and Limitations

This is a local, single-node Kubernetes security lab built for learning and practical verification.

It is not intended to represent a production Kubernetes environment. Production deployments require additional security measures, operational controls, monitoring, and infrastructure considerations.

## Author

Created as a hands-on Security Engineering project to explore Kubernetes security, system architecture, access control, and security verification.