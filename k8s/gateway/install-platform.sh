#!/usr/bin/env bash
# Installs the Gateway API CRDs and Istio (gateway only) on the CURRENT kube context.
# Safe to re-run: uses server-side apply and helm upgrade --install.
set -euo pipefail

GATEWAY_API_VERSION="v1.7.1"
ISTIO_VERSION="1.32.2"

echo "Context: $(kubectl config current-context)"

# 1. Gateway API definitions (standard channel)
kubectl apply --server-side -f \
  "https://github.com/kubernetes-sigs/gateway-api/releases/download/${GATEWAY_API_VERSION}/standard-install.yaml"

# 2. Istio Helm repo (moved to blob.istio.io in Dec 2026)
helm repo add istio https://blob.istio.io/istio-release/charts --force-update
helm repo update istio

# 3. Istio base (definitions) and istiod (the engine)
helm upgrade --install istio-base istio/base -n istio-system --create-namespace --version "${ISTIO_VERSION}"
helm upgrade --install istiod istio/istiod -n istio-system --version "${ISTIO_VERSION}" --wait

kubectl get gatewayclass
