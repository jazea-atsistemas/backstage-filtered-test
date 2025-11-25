# Test Application (Frontend + Backend) for Jenkins Pipelines

This folder contains a simple test application composed of:

- `backend/`: Node.js Express API exposing:
  - `GET /health`
  - `GET /api/message`
- `frontend/`: Static HTML/JS served by Nginx, calling the backend through `/api/message`
  (proxied by Nginx to `http://test-backend:4000` inside the cluster).

Both components include:

- A `Dockerfile`
- Kubernetes manifests under `k8s/`
- A `Jenkinsfile` for building, pushing and deploying

## How to integrate into the existing repository

1. Copy the `backend/` and `frontend/` folders into your monorepo, for example:

   ```text
   apps/
   └─ test-app/
      ├─ backend/
      └─ frontend/
   ```

2. Update in each `k8s/deployment.yaml`:
   - `image: REPLACE_WITH_REGISTRY/...` → set your real registry path
     (e.g. `ghcr.io/your-org/test-backend:1.0.0`).

3. In Jenkins:
   - Configure credentials:
     - `docker-registry-url`
     - `docker-registry-credentials-id`
   - Create two pipelines (or multibranch) pointing to the repo paths:
     - `apps/test-app/backend`
     - `apps/test-app/frontend`

4. Ensure your Jenkins agents have:
   - Docker CLI
   - `kubectl` configured to talk to the EKS cluster

From there, each pipeline will:
- Build & push the container image
- Apply the corresponding Kubernetes manifests
