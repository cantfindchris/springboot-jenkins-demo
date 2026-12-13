#!/bin/bash

set -e

cd "$(dirname "$0")"

echo "======================================"
echo "Starting Final Kubernetes Deployment"
echo "======================================"

# Check that all required files exist
for file in mysql-configmap.yaml pv.yaml pvc.yaml \
    jenkins-deployment.yaml nexus-deployment.yaml \
    mysql-deployment.yaml webapp-deployment.yaml \
    service.yaml Dockerfile pom.xml Jenkinsfile mvnw
do
    if [ ! -f "$file" ]; then
        echo "ERROR: Missing file: $file"
        exit 1
    fi
    echo "Found: $file"
done

# Start Minikube
echo "Starting Minikube..."
minikube start -p final-k8s --driver=docker \
    --cpus=4 --memory=8192 \
    --container-runtime=containerd

kubectl config use-context final-k8s
kubectl config set-context --current --namespace=default

# Apply ConfigMap and storage
echo "Applying ConfigMap and persistent storage..."
kubectl apply -f mysql-configmap.yaml
kubectl apply -f pv.yaml
kubectl apply -f pvc.yaml

# Deploy Jenkins, Nexus and MySQL
echo "Deploying Jenkins, Nexus and MySQL..."
kubectl apply -f jenkins-deployment.yaml
kubectl apply -f nexus-deployment.yaml
kubectl apply -f mysql-deployment.yaml

# Apply Services
echo "Creating Kubernetes Services..."
kubectl apply -f service.yaml

# Build Spring Boot JAR
echo "Building Spring Boot JAR..."
chmod +x mvnw
./mvnw -B -ntp clean package -DskipTests

# Build container image
echo "Building webapp container image..."
minikube -p final-k8s image build -t final-k8s-webapp:v1 .

# Deploy web application
echo "Deploying Spring Boot webapp..."
kubectl apply -f webapp-deployment.yaml
kubectl rollout restart deployment/webapp

# Verify deployment readiness
echo "Checking deployment readiness..."
kubectl rollout status deployment/jenkins --timeout=600s
kubectl rollout status deployment/nexus --timeout=600s
kubectl rollout status deployment/mysql --timeout=300s
kubectl rollout status deployment/webapp --timeout=300s

# Check all Kubernetes resources
echo "========== CONFIGMAPS =========="
kubectl get configmaps

echo "========== DEPLOYMENTS =========="
kubectl get deployments

echo "========== PODS =========="
kubectl get pods

echo "========== SERVICES =========="
kubectl get services

echo "========== ENDPOINTS =========="
kubectl get endpointslices

echo "========== PERSISTENT VOLUMES =========="
kubectl get pv

echo "========== PERSISTENT VOLUME CLAIMS =========="
kubectl get pvc

echo "======================================"
echo "DEPLOYMENT COMPLETED SUCCESSFULLY!"
echo "======================================"
