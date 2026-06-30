#!/usr/bin/env bash
set -euo pipefail

CLUSTER_NAME="devops-lab"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if kind get clusters | grep -q "^${CLUSTER_NAME}$"; then
  echo "Cluster '${CLUSTER_NAME}' already exists. Skipping creation."
else
  echo "Creating cluster '${CLUSTER_NAME}'..."
  kind create cluster --name "${CLUSTER_NAME}" --config "${ROOT_DIR}/kind/cluster-config.yaml"
fi

kubectl config current-context
kubectl get nodes -o wide
