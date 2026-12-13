AIRFLOW_VERSION := 3.4.0
CHART_VERSION   := 1.22.0
IMAGE           := airflow-studio:$(AIRFLOW_VERSION)
CLUSTER         := airflow-studio

export PATH       := $(HOME)/.local/bin:$(PATH)
export KUBECONFIG := $(CURDIR)/.kube/config

CONTEXT := kind-$(CLUSTER)
KUBECTL := kubectl --context $(CONTEXT) -n airflow
CHART   := apache-airflow/airflow --version $(CHART_VERSION) --kube-context $(CONTEXT) -n airflow -f deploy/values.yaml -f deploy/theme.yaml
PODS    := deployment,statefulset -l tier=airflow

.DEFAULT_GOAL := help

.PHONY: help up ui down resume apply reload demo image alerts wait status

help:
	@echo "Usage: make TARGET   (from an Ubuntu terminal, kept open)"
	@echo
	@echo "  up      Build and start Airflow, wait until every pod is Ready, list the pods"
	@echo "  ui      Forward the UI to http://localhost:8080 (Ctrl+C to stop)"
	@echo "  down    Delete the kind cluster and everything in it"
	@echo "  resume  After the Ubuntu terminal was reopened: restart the kind node and wait for the pods"
	@echo "          If resume fails, start afresh: make down up"
	@echo
	@echo "  alerts  Apply deploy/alerts.yaml, shown within about a minute, without any restart"
	@echo "  apply   Apply a changed setting of deploy/ and wait for the restarted pods"
	@echo "  reload  Rebuild the image (logos, DAGs, alerts class), load it and restart the Airflow pods"
	@echo "  demo    Trigger the demo DAG demo_task_states"
	@echo
	@echo "  wait    Wait until every pod is Ready (10 min at most)"
	@echo "  status  List the pods"

up:
	mkdir -p .kube
	kind create cluster --name $(CLUSTER) --config deploy/kind-config.yaml
	$(MAKE) image
	$(KUBECTL) create namespace airflow
	$(MAKE) alerts
	helm repo add apache-airflow https://airflow.apache.org
	helm repo update apache-airflow
	helm install airflow $(CHART)
	$(MAKE) wait status

ui:
	$(KUBECTL) port-forward svc/airflow-api-server 8080:8080

down:
	kind delete cluster --name $(CLUSTER)

resume:
	timeout 60 bash -c 'until docker info >/dev/null 2>&1; do sleep 2; done'
	docker start $(CLUSTER)-control-plane
	timeout 180 bash -c 'until $(KUBECTL) get --raw=/readyz >/dev/null 2>&1; do sleep 3; done'
	@# Right after the node starts, pods still show the status they had before the stop.
	sleep 20
	$(MAKE) wait status

apply: alerts
	helm upgrade airflow $(CHART)
	$(KUBECTL) rollout status $(PODS) --timeout=600s

reload: image
	$(KUBECTL) rollout restart $(PODS)
	$(KUBECTL) rollout status $(PODS) --timeout=600s

demo:
	$(KUBECTL) exec deploy/airflow-api-server -- airflow dags trigger demo_task_states

image:
	docker build -t $(IMAGE) -f image/Dockerfile .
	kind load docker-image $(IMAGE) --name $(CLUSTER)

alerts:
	$(KUBECTL) create configmap alerts --from-file=deploy/alerts.yaml --dry-run=client -o yaml | $(KUBECTL) apply -f -

wait:
	$(KUBECTL) wait --for=condition=Ready pod --all --field-selector='status.phase!=Succeeded' --timeout=600s

status:
	$(KUBECTL) get pods
