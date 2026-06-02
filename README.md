# Assignment 3 - DevOps: Containerization & Kubernetes Orchestration

**Student:** Ibrahim Asad  
**Roll Number:** F2023-658  
**Course:** Spring 2026

---

## Project Overview

A 3-tier web application deployed using Docker and Kubernetes:

- **Nginx** — Reverse proxy (frontend)
- **Flask API** — Backend REST API
- **MySQL** — Database

---

## Directory Structure
assignment3/
├── app/
│   ├── nginx/          # Nginx Dockerfile and config
│   ├── flask-api/      # Flask app, Dockerfile, requirements
│   └── docker-compose.yml
├── k8s/                # Kubernetes manifests
├── .github/workflows/  # GitHub Actions CI/CD
├── start.sh            # Startup script
└── README.md

---

## Quick Start

```bash
chmod +x start.sh
./start.sh
```

---

## Manual Setup

### Prerequisites
- Docker
- Minikube
- kubectl

### Run with Docker Compose
```bash
cd app
docker compose up -d
curl http://localhost/health
```

### Run with Kubernetes
```bash
kubectl apply -f k8s/namespace.yml
kubectl apply -f k8s/mysql-secret.yml
kubectl apply -f k8s/mysql-pv.yml
kubectl apply -f k8s/mysql-pvc.yml
kubectl apply -f k8s/flask-configmap.yml
kubectl apply -f k8s/nginx-configmap.yml
kubectl apply -f k8s/mysql-deployment.yml
kubectl apply -f k8s/mysql-service.yml
kubectl apply -f k8s/flask-deployment.yml
kubectl apply -f k8s/flask-service.yml
kubectl apply -f k8s/nginx-deployment.yml
kubectl apply -f k8s/nginx-service.yml
```

---

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /health | Health check |
| GET | /api/items | Get all items |
| POST | /api/items | Create new item |
| DELETE | /api/items/<id> | Delete item |

---

## CI/CD Pipeline

GitHub Actions automatically builds and pushes Docker images to DockerHub on every push to `main` branch.

**DockerHub Images:**
- `ibrahimsdockerhub/flask-api:latest`
- `ibrahimsdockerhub/nginx-proxy:latest`

---

## Kubernetes Features Demonstrated

- Namespace isolation
- ConfigMaps and Secrets
- PersistentVolume and PersistentVolumeClaim
- Deployments with health probes
- ClusterIP and NodePort services
- Scaling to 3 replicas
- Rolling updates and rollback
- Self-healing pods
