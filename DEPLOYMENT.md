# YellowPad Deployment Guide

## Prerequisites

Before starting, ensure the following are ready:

- **Hardware**
  - At least 4 CPU cores
  - 8 GB RAM
  - 20 GB disk space
- **Software**
  - Kubernetes cluster (v1.27+ recommended)
  - `kubectl` configured for the target cluster
  - `helm` (v3+)
  - `k3d` (if running locally)
  - Docker CLI
  - Bash shell
- **Access**
  - Cluster admin or sufficient privileges to create namespaces, secrets, and deploy Helm charts
  - Network access to pull container images from public or private registries

---

## Quick-start Steps

1. **Clone the repository**

   ```bash
   git clone <repo-url> yellowpad
   cd yellowpad
   ```

2. Build docker image and push to registry.

`docker build -t <registry>/<project>/yellowpad:latest .`

`docker push <registry>/<project>/yellowpad:latest`

Replace `<registry>/<project>` with your Docker registry and project path.
Ensure you are logged in to the registry (docker login <registry>)

Dont forget to adjust values.yaml file with your repository

```
image:
  <registry>/<project>
```

3. Run the bootstrap script

```
bash devops-exercise/k8s/bootstrap.sh
```

This script will:

- Create a k3d cluster named yellowpad (if it doesn’t exist)

- Create the yellowpad namespace

- Prompt for Postgres username and password and create a Kubernetes secret

- Deploy all required Helm charts

4. Optional: Verify Helm deployments

```
helm list -n yellowpad
```

---

# Architecture Overview

YellowPad consists of multiple services communicating via Kubernetes internal DNS and service networking:

![YellowPad Architecture](image.png)

- API Gateway orchestrates requests

- PostgreSQL stores metadata, pgvector for embeddings

- Redis caches document status

- MinIO stores document files

- Document Processor handles document ingestion and vectorization

# Common Issues

1 .PostgreSQL fails to initialize

Cause: Mounted volume contains lost+found or is not empty

Fix: Use the PGDATA subdirectory (/var/lib/postgresql/data/pgdata) or recreate the PVC

2. Nginx upstream host not found

Cause: Running API Gateway container standalone or Service names mismatch

Fix: Ensure api-gateway and other services have proper Kubernetes Services; Nginx upstreams must match Service names

3. Health check failing

Cause: Dependent service (Redis, MinIO, Postgres) not ready yet

Fix: Wait a few seconds and retry /healthz or check logs:

```
kubectl logs <pod-name> -n yellowpad
```
