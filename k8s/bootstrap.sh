#!/bin/bash
set -e

CLUSTER_NAME="yellowpad"
NAMESPACE="yellowpad"

# Ask user for Postgres credentials
read -p "Enter Postgres username: " PG_USER
read -sp "Enter Postgres password: " PG_PASSWORD
echo

# Check if cluster already exists
if k3d cluster list | grep -qw "$CLUSTER_NAME"; then
  echo "Cluster '$CLUSTER_NAME' already exists. Skipping creation..."
else
  echo "Creating k3d cluster '$CLUSTER_NAME'..."
  k3d cluster create "$CLUSTER_NAME"
fi

# Ensure cluster is running
echo "Verifying cluster status..."
kubectl cluster-info --context "k3d-$CLUSTER_NAME" >/dev/null 2>&1 && \
  echo "Cluster '$CLUSTER_NAME' is running." || \
  echo "Cluster '$CLUSTER_NAME' is not running or not reachable."

# Create namespace
echo "Creating namespace '$NAMESPACE'..."
kubectl create namespace "$NAMESPACE" || echo "Namespace '$NAMESPACE' already exists."

# Create Kubernetes secret
echo "Creating secret 'yellowpad-secrets' in namespace '$NAMESPACE'..."
kubectl create secret generic yellowpad-secrets \
  --from-literal=POSTGRES_USER="$PG_USER" \
  --from-literal=POSTGRES_PASSWORD="$PG_PASSWORD" \
  --from-literal=MINIO_ACCESS_KEY="minioadmin" \
  --from-literal=MINIO_SECRET_KEY="minioadmin" \
  -n "$NAMESPACE" \
  --dry-run=client -o yaml | kubectl apply -f -

echo "Secrets created successfully."

# Placeholder for Helm charts
echo "Ready to install Helm charts."

helm upgrade --install --namespace yellowpad --create-namespace postgres postgres
helm upgrade --install --namespace yellowpad --create-namespace minio minio
helm upgrade --install --namespace yellowpad --create-namespace redis redis
helm upgrade --install --namespace yellowpad --create-namespace api-gateway api-gateway
helm upgrade --install --namespace yellowpad --create-namespace document-processor document-processor
helm upgrade --install --namespace yellowpad --create-namespace web-ui web-ui
