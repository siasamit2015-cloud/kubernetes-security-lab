# Kubernetes Security Test Plan

## 1. Purpose

The purpose of this test plan is to verify that the security controls implemented in the Kubernetes Security Lab work as intended.

The tests focus on access control, network isolation, container security, and secret access.

Both positive and negative test cases are included.

## 2. Test Scope

The following security areas are covered:

- Kubernetes Role-Based Access Control (RBAC)
- Network Policies
- Container Security
- Secret Access Control

## 3. Test Environment

The tests are performed in a local, single-node Kubernetes environment.

The environment uses:

- Kubernetes
- Docker
- Linux containers
- Kubernetes ServiceAccounts
- Kubernetes Network Policies

## 4. Test Cases

### TC-01: Authorized Pod Access

**Objective:** Verify that an authorized ServiceAccount can list pods in the permitted namespace.

**Expected Result:** The ServiceAccount can list pods in the `rbac-lab` namespace.

### TC-02: Unauthorized Secret Access

**Objective:** Verify that an unauthorized ServiceAccount cannot access Kubernetes Secrets.

**Expected Result:** The access request is denied.

### TC-03: Restricted Secret Access

**Objective:** Verify that a ServiceAccount with specific Secret permissions can access only the permitted Secret.

**Expected Result:** The ServiceAccount can access the designated Secret but cannot access other Secrets.

### TC-04: Network Traffic Restriction

**Objective:** Verify that unauthorized pods cannot communicate with the application.

**Expected Result:** Network traffic from unauthorized pods is blocked by the NetworkPolicy.

### TC-05: Authorized Frontend Communication

**Objective:** Verify that authorized frontend pods can communicate with the application.

**Expected Result:** The frontend pod can reach the application on TCP port 8080.

### TC-06: Non-Root Container Execution

**Objective:** Verify that the application container runs as a non-root user.

**Expected Result:** The container runs with a non-root user ID.

### TC-07: Read-Only Root Filesystem

**Objective:** Verify that the application container cannot write to its root filesystem.

**Expected Result:** Write operations to the container root filesystem are denied.

### TC-08: Privilege Escalation Restriction

**Objective:** Verify that privilege escalation is disabled for the application container.

**Expected Result:** The container is configured with `allowPrivilegeEscalation: false`.

## 5. Test Result Recording

Each test case should be executed and its actual result documented.

The following information should be recorded:

- Test case ID
- Test execution date
- Test result (PASS or FAIL)
- Actual observation
- Evidence or command output

## 6. Test Completion Criteria

A test case is considered successful when the actual result matches the expected result.

Any unexpected behavior should be investigated and documented.

Test results are recorded separately in the security verification documentation.

## 7. Test Results

Executed in the `minikube-calico` cluster on 2026-11-26. Commands are in `scripts/verify-lab.sh`.

| ID | Result | Observation |
|---|---|---|
| TC-01 | PASS | `kubectl auth can-i list pods -n rbac-lab` returned `yes` |
| TC-02 | PASS | `kubectl auth can-i get secrets -n rbac-lab` returned `no` |
| TC-03 | PASS | `secret-reader` returned `yes` for `secrets/app-db-secret` |
| TC-04 | PASS | Curl from a pod without `role=frontend` was blocked |
| TC-05 | PASS | Curl from a pod with `role=frontend` returned the app response |
| TC-06 | PASS | `id` returned `uid=1000 gid=1000` |
| TC-07 | PASS | `touch /testfile` failed with `Read-only file system` |
| TC-08 | PASS | Manifest sets `allowPrivilegeEscalation: false` |
