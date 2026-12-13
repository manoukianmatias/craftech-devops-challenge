#!/usr/bin/env bash

set -euo pipefail

CLUSTER_NAME="craftech"
NAMESPACE="craftech"
CONTEXT="kind-${CLUSTER_NAME}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Verify required tools.
echo "[1/8] Checking prerequisites..."

for cmd in docker kind kubectl curl; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Error: $cmd is not installed."
        exit 1
    fi
done

docker info >/dev/null

# Create the local Kubernetes cluster.
echo "[2/8] Creating Kind cluster..."

if ! kind get clusters | grep -qx "$CLUSTER_NAME"; then
    kind create cluster \
        --name "$CLUSTER_NAME" \
        --config "$SCRIPT_DIR/kind-config.yaml"
else
    echo "Cluster already exists."
fi

# Build application images.
echo "[3/8] Building Docker images..."

docker build \
    -t craftech-backend:local \
    "$PROJECT_DIR/backend"

docker build \
    -t craftech-frontend:local \
    "$PROJECT_DIR/frontend"

docker pull --platform linux/amd64 postgres:12.0-alpine

# Import images into Kind using a platform-specific archive.
echo "[4/8] Loading images into Kind..."

IMAGE_ARCHIVE="$(mktemp --suffix=.tar)"

trap 'rm -f "$IMAGE_ARCHIVE"' EXIT

docker save --platform linux/amd64 \
    -o "$IMAGE_ARCHIVE" \
    craftech-backend:local \
    craftech-frontend:local \
    postgres:12.0-alpine

kind load image-archive "$IMAGE_ARCHIVE" \
    --name "$CLUSTER_NAME"

# Create namespace, configuration and local credentials.
echo "[5/8] Applying configuration..."

kubectl --context "$CONTEXT" apply \
    -f "$SCRIPT_DIR/namespace.yaml"

kubectl --context "$CONTEXT" apply \
    -f "$SCRIPT_DIR/configmap.yaml"

if ! kubectl --context "$CONTEXT" \
    get secret craftech-secret \
    -n "$NAMESPACE" >/dev/null 2>&1; then

    kubectl --context "$CONTEXT" create secret generic craftech-secret \
        --namespace "$NAMESPACE" \
        --from-literal=POSTGRES_USER=craftech \
        --from-literal=POSTGRES_PASSWORD=craftech_local_password
fi

# Deploy PostgreSQL and wait for availability.
echo "[6/8] Deploying PostgreSQL..."

kubectl --context "$CONTEXT" apply \
    -f "$SCRIPT_DIR/postgres.yaml"

kubectl --context "$CONTEXT" rollout status \
    deployment/postgres \
    -n "$NAMESPACE" \
    --timeout=180s

# Deploy backend and frontend.
echo "[7/8] Deploying application..."

kubectl --context "$CONTEXT" apply \
    -f "$SCRIPT_DIR/backend.yaml"

kubectl --context "$CONTEXT" rollout status \
    deployment/backend \
    -n "$NAMESPACE" \
    --timeout=180s

kubectl --context "$CONTEXT" apply \
    -f "$SCRIPT_DIR/frontend.yaml"

kubectl --context "$CONTEXT" rollout status \
    deployment/frontend \
    -n "$NAMESPACE" \
    --timeout=180s

# Deploy ingress controller and routing rules.
echo "[8/8] Configuring Ingress..."

kubectl --context "$CONTEXT" apply \
    -f "$SCRIPT_DIR/ingress-controller.yaml"

kubectl --context "$CONTEXT" rollout status \
    deployment/traefik \
    -n "$NAMESPACE" \
    --timeout=180s

kubectl --context "$CONTEXT" apply \
    -f "$SCRIPT_DIR/ingress.yaml"

# Validate application availability.
curl --fail --silent --show-error \
    --retry 20 \
    --retry-delay 3 \
    --retry-all-errors \
    http://127.0.0.1:8080/ >/dev/null

# Display deployment status.
kubectl --context "$CONTEXT" get \
    deployments,pods,services,ingress,pvc \
    -n "$NAMESPACE"

echo ""
echo "Deployment completed successfully."
echo "Application URL: http://localhost:8080"