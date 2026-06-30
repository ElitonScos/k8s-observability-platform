#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

kubectl apply -f "${ROOT_DIR}/manifests/namespace.yaml"
kubectl apply -f "${ROOT_DIR}/manifests/postgres/"
kubectl apply -f "${ROOT_DIR}/manifests/rabbitmq/"

kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
kubectl patch -n kube-system deployment metrics-server --type=json \
  -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]' || true

helm upgrade --install app "${ROOT_DIR}/helm/app-chart" \
  --namespace devops-platform --create-namespace

kubectl wait --namespace devops-platform \
  --for=condition=ready pod --selector=app=vaultapi --timeout=180s || true
kubectl wait --namespace devops-platform \
  --for=condition=ready pod --selector=app=eventrelay --timeout=180s || true

kubectl get pods,svc,ingress,hpa -n devops-platform
