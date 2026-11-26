#!/usr/bin/env bash
# Quick verification of the hardened lab state.
# Run against a running Minikube cluster.
set -uo pipefail

echo "== Workloads, services and network policies =="
kubectl get deploy,svc,netpol -n default

echo
echo "== Container user (expect uid=1000) =="
kubectl exec deploy/phase3-app -- id

echo
echo "== RBAC checks =="
echo -n "app-reader list pods in rbac-lab (expect yes): "
kubectl auth can-i list pods -n rbac-lab --as=system:serviceaccount:rbac-lab:app-reader
echo -n "app-reader get secrets in rbac-lab (expect no): "
kubectl auth can-i get secrets -n rbac-lab --as=system:serviceaccount:rbac-lab:app-reader
echo -n "app-reader list pods in default (expect no): "
kubectl auth can-i list pods -n default --as=system:serviceaccount:rbac-lab:app-reader
echo -n "secret-reader get app-db-secret (expect yes): "
kubectl auth can-i get secrets/app-db-secret -n default --as=system:serviceaccount:default:secret-reader
