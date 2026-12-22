#!/usr/bin/env bash
# kind ONLY: installs metrics-server so HPA and `kubectl top` work.
# Do NOT use on AKS (metrics-server is built in), and never use
# --kubelet-insecure-tls on a real cluster.
set -euo pipefail

METRICS_SERVER_CHART_VERSION="3.14.0"

echo "Context: $(kubectl config current-context)"

helm repo add metrics-server https://kubernetes-sigs.github.io/metrics-server/ --force-update
helm repo update metrics-server
helm upgrade --install metrics-server metrics-server/metrics-server \
  -n kube-system \
  --version "${METRICS_SERVER_CHART_VERSION}" \
  --set 'args={--kubelet-insecure-tls}' \
  --wait

kubectl top nodes
