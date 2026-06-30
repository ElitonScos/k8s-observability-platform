#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

helm upgrade --install monitoring prometheus-community/kube-prometheus-stack \
  --namespace monitoring --create-namespace \
  -f "${ROOT_DIR}/observability/values-prometheus.yaml" \
  --wait --timeout 10m

kubectl create configmap devops-platform-dashboard \
  --namespace monitoring \
  --from-file=devops-platform.json="${ROOT_DIR}/observability/grafana-dashboard.json" \
  --dry-run=client -o yaml | kubectl apply -f -
kubectl label configmap devops-platform-dashboard -n monitoring grafana_dashboard=1 --overwrite

kubectl apply -f "${ROOT_DIR}/observability/servicemonitors.yaml" || true

echo "Monitoring installed."
echo "Grafana:    kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80   (admin/admin)"
echo "Prometheus: kubectl port-forward -n monitoring svc/monitoring-kube-prometheus-prometheus 9090:9090"
