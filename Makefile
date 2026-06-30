.PHONY: up cluster ingress monitoring apps status grafana prometheus down clean lint

up: cluster ingress monitoring apps status

cluster:
	bash scripts/01-create-cluster.sh

ingress:
	bash scripts/02-install-ingress.sh

monitoring:
	bash scripts/03-install-monitoring.sh

apps:
	bash scripts/04-deploy-apps.sh

status:
	kubectl get pods,svc,ingress,hpa -n devops-platform

grafana:
	kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80

prometheus:
	kubectl port-forward -n monitoring svc/monitoring-kube-prometheus-prometheus 9090:9090

lint:
	helm lint helm/app-chart

down:
	helm uninstall app -n devops-platform || true
	kubectl delete -f manifests/rabbitmq/ -f manifests/postgres/ || true

clean:
	kind delete cluster --name devops-lab
