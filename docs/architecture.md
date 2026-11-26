
# Kubernetes Security Lab – Architecture

## 1. Purpose and Scope

This document describes the architecture of the Kubernetes Security Lab.

The lab explores Kubernetes application deployment, access control, network isolation, and container security through practical implementation and verification.

It uses a local, single-node Kubernetes cluster for learning and security testing. It is not intended to represent a production environment.

## 2. Environment Overview

The lab runs locally using the following environment:

- Operating system: Windows 11
- Linux environment: WSL 2 with Ubuntu
- Container platform: Docker Desktop
- Kubernetes distribution: Minikube
- Container runtime: containerd
- Kubernetes workload: Python HTTP application

The Minikube cluster contains a single node.

A second cluster profile, `minikube-calico`, uses the Calico CNI. NetworkPolicy enforcement was verified there, because the default CNI does not reliably enforce NetworkPolicy.

The application image `phase3-demo:0.1` is configured with `imagePullPolicy: Never`. Kubernetes therefore expects the image to be available locally rather than pulling it from a remote registry.

## 3. Architecture Overview

The lab contains two main Kubernetes namespaces:

- `default`: Hosts the application Deployment, Service, and NetworkPolicy.
- `rbac-lab`: Hosts the RBAC test environment, including a dedicated ServiceAccount and namespace-scoped permissions.

### Architecture Diagram

```text
              Developer
          Windows / VS Code
                  |
             WSL 2 Ubuntu
                  |
          kubectl / Docker CLI
                  |
               Minikube
          Single Kubernetes Node
                  |
       +----------+-----------+
       |                      |
       v                      v
  default namespace      rbac-lab namespace
       |                      |
  phase3-app              app-reader
  Deployment              ServiceAccount
  2 replicas                   |
       |                  RoleBinding
  Python HTTP                   |
  container                    Role
       |                  pod-reader-role
    Service                     |
    TCP 8080                Pods only
       |
  NetworkPolicy
  frontend only
  TCP 8080
```

## 4. Application Components

### 4.1 Deployment

The application is deployed using a Kubernetes Deployment named `phase3-app`.

The Deployment configuration specifies:

- Two application replicas.
- Container image: `phase3-demo:0.1`.
- Container port: `8080`.
- Application label: `app: phase3-app`.

The Deployment maintains the desired number of application Pod replicas.

### 4.2 Service

A Kubernetes Service named `phase3-app` exposes the application internally.

The Service configuration specifies:

- Service port: `8080`.
- Target container port: `8080`.
- Protocol: TCP.
- Service type: ClusterIP (Kubernetes default).

The Service selects Pods using the label `app: phase3-app`.

This provides a stable internal endpoint for communication with the application Pods.

## 5. Network Communication

Network communication to the application is restricted using a Kubernetes NetworkPolicy named `allow-frontend-to-phase3-app`.

The policy:

- Selects Pods labeled `app: phase3-app`.
- Controls incoming (Ingress) traffic.
- Allows TCP traffic on port `8080`.
- Allows traffic only from Pods labeled `role: frontend` in the same namespace.

Other ingress traffic to the selected application Pods is not allowed by this policy.

The NetworkPolicy requires a network plugin that supports and enforces Kubernetes NetworkPolicies.

## 6. Access Control – RBAC

The RBAC configuration is deployed in the `rbac-lab` namespace.

It contains:

- ServiceAccount: `app-reader`
- Role: `pod-reader-role`
- RoleBinding: `app-reader-binding`

The Role grants the following permissions:

- `get` Pods
- `list` Pods
- `watch` Pods

These permissions apply only to Pods in the `rbac-lab` namespace.

The Role does not grant access to Secrets or resources in other namespaces.

## 7. Container Security

The application Deployment uses several container security settings.

### 7.1 Non-Root Execution

The Pod security context specifies:

- `runAsNonRoot: true`
- `runAsUser: 1000`
- `runAsGroup: 1000`
- `fsGroup: 1000`

This configuration is intended to prevent the application from running as the root user.

### 7.2 Restricted Container Privileges

The container security context specifies:

- `allowPrivilegeEscalation: false`
- `readOnlyRootFilesystem: true`
- `capabilities.drop: ["ALL"]`

These settings reduce the privileges available to the application container and restrict writes to its root filesystem.

## 8. Design Decisions

The lab uses a local single-node Kubernetes cluster to make deployment and security testing accessible in a controlled environment.

The application is separated from the RBAC test resources using Kubernetes namespaces.

A dedicated ServiceAccount and namespace-scoped Role are used to demonstrate the principle of least privilege.

NetworkPolicy is used to restrict application ingress traffic.

Container security settings are applied to reduce the impact of a potential application compromise.

## 9. Limitations

This lab has several limitations:

- It runs on a single Kubernetes node.
- It does not provide production-grade high availability.
- The application image is locally built and is not pulled from a secured image registry.
- Image vulnerability scanning is not included in the current configuration.
- Centralized logging and monitoring are outside the current scope.
- NetworkPolicy enforcement depends on the network plugin.

These limitations are considered when assessing the security of the lab.

## 10. Related Documentation

- [Security Test Plan](test-plan.md)
- [Security Verification and Risk Assessment](security-verification.md)
