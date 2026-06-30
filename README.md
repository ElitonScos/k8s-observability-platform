# k8s-observability-platform

Local Kubernetes platform with full observability, running entirely on a free `kind` cluster. Orchestrates two services (`vaultapi` and `eventrelay`) together with PostgreSQL and RabbitMQ, exposed through an NGINX Ingress, packaged as a custom Helm chart and monitored with Prometheus and Grafana. Designed to demonstrate Kubernetes orchestration, Helm packaging, autoscaling and production-grade observability without any paid cloud.

---

## Architecture

```
                          Internet / Browser
                                  │  :80
                          NGINX Ingress
                                  │
        ┌─────────────────────────┴─────────────────────────┐
        │            namespace: devops-platform              │
        │   vaultapi (x2 + HPA)        eventrelay (x2)        │
        │        │                          │                │
        │        └──────────► PostgreSQL ◄──┘                │
        │                          eventrelay ──► RabbitMQ   │
        └─────────────────────────┬─────────────────────────┘
                                  │ scrape /metrics
        ┌─────────────────────────┴─────────────────────────┐
        │              namespace: monitoring                 │
        │   Prometheus ──► Grafana        Alertmanager       │
        └────────────────────────────────────────────────────┘
```

---

## Stack

| Component | Technology | Role |
|-----------|-----------|------|
| Cluster | kind | Local Kubernetes in Docker (3 nodes) |
| Ingress | NGINX Ingress | External HTTP routing (port 80/443) |
| Apps | vaultapi, eventrelay | Deployments (2 replicas), Service, Ingress, HPA |
| Database | PostgreSQL | StatefulSet with persistent volume (PVC) |
| Messaging | RabbitMQ | AMQP broker with metrics endpoint |
| Packaging | Custom Helm chart | Single parametrized chart deploys the app |
| Metrics | Prometheus | Scraping via ServiceMonitor |
| Dashboards | Grafana | Provisioned dashboard as code |
| Alerting | Alertmanager | Bundled with kube-prometheus-stack |
| Autoscaling | HPA + metrics-server | Scales vaultapi on CPU usage |

---

## Getting Started

Requirements (all free): Docker, kubectl, kind, Helm.

```bash
git clone https://github.com/ElitonScos/k8s-observability-platform.git
cd k8s-observability-platform

bash scripts/01-create-cluster.sh
bash scripts/02-install-ingress.sh
bash scripts/03-install-monitoring.sh
bash scripts/04-deploy-apps.sh
```

Or via Makefile:
```bash
make up
```

Validate:
```bash
kubectl get pods,svc,ingress,hpa -n devops-platform
curl http://vaultapi.localtest.me/metrics
```

---

## Observability

```bash
kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80
```

Open `http://localhost:3000` (admin / admin) and select the dashboard **DevOps Platform - Apps Overview** (request rate, 5xx errors, ready replicas, CPU per pod).

Prometheus:
```bash
kubectl port-forward -n monitoring svc/monitoring-kube-prometheus-prometheus 9090:9090
```

---

## Autoscaling

```bash
kubectl get hpa -n devops-platform -w
```

The `vaultapi` HPA scales from 2 to 6 replicas at 70% average CPU, using metrics-server.

---

## Scripts

| Script | Description |
|--------|-------------|
| `scripts/01-create-cluster.sh` | Create the kind cluster (3 nodes) |
| `scripts/02-install-ingress.sh` | Install the NGINX Ingress controller |
| `scripts/03-install-monitoring.sh` | Install Prometheus, Grafana, Alertmanager and the dashboard |
| `scripts/04-deploy-apps.sh` | Deploy PostgreSQL, RabbitMQ, metrics-server and the app (Helm) |

---

## Project Structure

```
k8s-observability-platform/
├── kind/
│   └── cluster-config.yaml      — local cluster with port mappings 80/443
├── manifests/                   — raw Kubernetes manifests
│   ├── namespace.yaml
│   ├── postgres/                — statefulset, service, secret
│   ├── rabbitmq/                — deployment, service
│   ├── eventrelay/              — deployment, service, configmap
│   └── vaultapi/                — deployment, service, ingress, hpa
├── helm/app-chart/              — same app packaged as a Helm chart
│   ├── Chart.yaml
│   ├── values.yaml
│   └── templates/               — deployment, service, ingress, hpa, servicemonitor
├── observability/
│   ├── values-prometheus.yaml   — kube-prometheus-stack values
│   ├── servicemonitors.yaml     — app scraping config
│   └── grafana-dashboard.json   — provisioned dashboard
├── scripts/                     — 01 to 04, execution order
├── Makefile
└── README.md
```

The `manifests/` folder shows raw Kubernetes objects; the `helm/app-chart/` folder packages the same workload as a reusable, parametrized chart. The Deployments use a public example image that exposes `/metrics` so observability works out of the box; swap `image` in `values.yaml` (or the manifests) for `ghcr.io/elitonscos/<service>` once your own images are published.

---

## Cleanup

```bash
make clean
```
