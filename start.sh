#!/bin/bash

# ============================================
# Assignment 3 - Complete Startup Script
# Student: Ibrahim Asad (F2023-658)
# ============================================

set -e

echo "============================================"
echo "  Assignment 3 - Kubernetes Deployment"
echo "  Student: Ibrahim Asad (F2023-658)"
echo "============================================"

# Step 1: Check Docker is running
echo ""
echo "[1/7] Checking Docker..."
if ! docker info > /dev/null 2>&1; then
    echo "Docker is not running. Starting Docker..."
    sudo systemctl start docker
    sleep 5
else
    echo "Docker is running."
fi

# Step 2: Start Minikube
echo ""
echo "[2/7] Starting Minikube..."
if minikube status | grep -q "Running"; then
    echo "Minikube is already running."
else
    minikube start --driver=docker --memory=2048 --cpus=2
fi
echo "Minikube started successfully."

# Step 3: Apply namespace and config first
echo ""
echo "[3/7] Applying namespace, secrets and configmaps..."
kubectl apply -f k8s/namespace.yml
kubectl apply -f k8s/mysql-secret.yml
kubectl apply -f k8s/flask-configmap.yml
kubectl apply -f k8s/nginx-configmap.yml
echo "Namespace, secrets and configmaps applied."

# Step 4: Apply storage
echo ""
echo "[4/7] Applying persistent storage..."
kubectl apply -f k8s/mysql-pv.yml
kubectl apply -f k8s/mysql-pvc.yml
echo "PersistentVolume and PersistentVolumeClaim applied."

# Step 5: Apply deployments and services
echo ""
echo "[5/7] Applying deployments and services..."
kubectl apply -f k8s/mysql-deployment.yml
kubectl apply -f k8s/mysql-service.yml
kubectl apply -f k8s/flask-deployment.yml
kubectl apply -f k8s/flask-service.yml
kubectl apply -f k8s/nginx-deployment.yml
kubectl apply -f k8s/nginx-service.yml
echo "All deployments and services applied."

# Step 6: Wait for all pods to be ready
echo ""
echo "[6/7] Waiting for all pods to be ready (this may take a few minutes)..."
kubectl wait --for=condition=ready pod -l app=mysql -n assignment3 --timeout=180s
echo "MySQL is ready."
kubectl wait --for=condition=ready pod -l app=flask-api -n assignment3 --timeout=180s
echo "Flask API is ready."
kubectl wait --for=condition=ready pod -l app=nginx -n assignment3 --timeout=180s
echo "Nginx is ready."

# Step 7: Scale Flask to 3 replicas and verify
echo ""
echo "[7/7] Scaling Flask API to 3 replicas..."
kubectl scale deployment flask-api --replicas=3 -n assignment3
kubectl wait --for=condition=ready pod -l app=flask-api -n assignment3 --timeout=120s
echo "Flask API scaled to 3 replicas."

# Final verification
echo ""
echo "============================================"
echo "  Verifying Application..."
echo "============================================"

MINIKUBE_IP=$(minikube ip)

echo ""
echo "Running health check..."
sleep 5
HEALTH=$(curl -s http://$MINIKUBE_IP:30080/health)
echo "Health: $HEALTH"

echo ""
echo "Creating a test item..."
curl -s -X POST http://$MINIKUBE_IP:30080/api/items \
  -H "Content-Type: application/json" \
  -d '{"name": "Startup Test", "description": "Created by start.sh"}'

echo ""
echo "Fetching all items..."
curl -s http://$MINIKUBE_IP:30080/api/items

echo ""
echo "Getting pod status..."
kubectl get pods -n assignment3

echo ""
echo "Getting services..."
kubectl get services -n assignment3

echo ""
echo "============================================"
echo "  Application is UP and RUNNING!"
echo "============================================"
echo ""
echo "  Access URL : http://$MINIKUBE_IP:30080"
echo "  Health     : http://$MINIKUBE_IP:30080/health"
echo "  API Items  : http://$MINIKUBE_IP:30080/api/items"
echo ""
echo "============================================"
