# Final Kubernetes Deployment Project

Author: Christian Torres

## Project Overview

This project demonstrates the deployment of a Spring Boot
Hello World application using Kubernetes and Minikube.

Jenkins retrieves source code from GitHub, builds a JAR
using Maven, and uploads the artifact to Nexus Repository
Manager. The Spring Boot application connects to a MySQL
database running inside the Kubernetes cluster.

## GitHub Repository

https://github.com/cantfindchris/springboot-jenkins-demo/tree/final-k8s

Branch: final-k8s

## Technologies Used

- Java 21
- Spring Boot
- Maven
- Git and GitHub
- Docker Desktop
- Kubernetes
- Minikube
- Jenkins
- Sonatype Nexus Repository
- MySQL 8.4
- Bash

## Prerequisites

Install the following before running the project:

- Docker Desktop
- Minikube
- kubectl
- Java JDK 21 or a compatible newer JDK
- Git

The Maven Wrapper is included in the project.

Recommended Docker Desktop resources:

- CPU: 6 cores
- Memory: 10 GB

Minikube configuration:

- Profile: final-k8s
- CPU: 4 cores
- Memory: 8192 MB
- Driver: Docker
- Container runtime: containerd

## Project Files

| File | Description |
| --- | --- |
| jenkins-deployment.yaml | Jenkins deployment and storage claim |
| nexus-deployment.yaml | Nexus deployment and storage claim |
| mysql-deployment.yaml | MySQL database deployment |
| mysql-configmap.yaml | MySQL configuration |
| webapp-deployment.yaml | Spring Boot application deployment |
| pv.yaml | MySQL Persistent Volume |
| pvc.yaml | MySQL Persistent Volume Claim |
| service.yaml | Kubernetes Services |
| Jenkinsfile | Jenkins build and upload pipeline |
| Dockerfile | Spring Boot container image configuration |
| deploy.sh | Automated deployment script |
| pom.xml | Maven project configuration |
| src/ | Java application source code |
| README.md | Project documentation |

## Container Images

| Application | Image |
| --- | --- |
| Jenkins | jenkins/jenkins:lts-jdk21 |
| Nexus | sonatype/nexus3:latest |
| MySQL | mysql:8.4 |
| Webapp | final-k8s-webapp:v1 |
| Java runtime | eclipse-temurin:21-jre |
| Volume permissions | busybox:1.37 |

## Automated Deployment

Start Docker Desktop before running the script.

Make the deployment script executable:

```bash
chmod +x deploy.sh
```

Run the deployment script:

```bash
./deploy.sh
```

The script starts Minikube, applies the Kubernetes
configuration files, builds the Spring Boot JAR,
creates the container image, deploys the application,
and verifies the Kubernetes resources.

## Manual Deployment

### Start Minikube

```bash
minikube start -p final-k8s --driver=docker \
    --cpus=4 --memory=8192 \
    --container-runtime=containerd
```

```bash
kubectl config use-context final-k8s
kubectl config set-context --current --namespace=default
kubectl get nodes
```

### Task 4 - MySQL ConfigMap

Apply:

```bash
kubectl apply -f mysql-configmap.yaml
```

Verify:

```bash
kubectl get configmap
kubectl describe configmap mysql-config
```

### Task 7 - Persistent Volume

Apply:

```bash
kubectl apply -f pv.yaml
```

Verify:

```bash
kubectl get pv
kubectl describe pv mysql-pv
```

### Task 8 - Persistent Volume Claim

Apply:

```bash
kubectl apply -f pvc.yaml
```

Verify:

```bash
kubectl get pvc
kubectl describe pvc mysql-pvc
```

### Task 1 - Jenkins Deployment

Apply:

```bash
kubectl apply -f jenkins-deployment.yaml
```

Verify:

```bash
kubectl rollout status deployment/jenkins --timeout=600s
kubectl get deployment jenkins
kubectl get pods -l app=jenkins
kubectl get pvc jenkins-pvc
```

### Task 2 - Nexus Deployment

Apply:

```bash
kubectl apply -f nexus-deployment.yaml
```

Verify:

```bash
kubectl rollout status deployment/nexus --timeout=600s
kubectl get deployment nexus
kubectl get pods -l app=nexus
kubectl get pvc nexus-pvc
```

### Task 3 - MySQL Deployment

Apply:

```bash
kubectl apply -f mysql-deployment.yaml
```

Verify:

```bash
kubectl rollout status deployment/mysql --timeout=300s
kubectl get deployment mysql
kubectl get pods -l app=mysql
```

Test the database connection:

```bash
kubectl exec -it deployment/mysql -- \
    mysql -h 127.0.0.1 -u appuser -p finaldb
```

Enter the local database password from mysql-configmap.yaml.

```sql
SHOW DATABASES;
SELECT DATABASE();
exit;
```

### Task 9 - Kubernetes Services

Apply:

```bash
kubectl apply -f service.yaml
```

Verify:

```bash
kubectl get services
kubectl get endpointslices
```

### Task 6 - Spring Boot Webapp Deployment

Build the Spring Boot JAR:

```bash
chmod +x mvnw
./mvnw clean package -DskipTests
ls -lh target/*.jar
```

Build the container image inside Minikube:

```bash
minikube -p final-k8s image build -t final-k8s-webapp:v1 .
```

Verify the image:

```bash
minikube -p final-k8s image ls | grep final-k8s-webapp
```

Apply the webapp deployment:

```bash
kubectl apply -f webapp-deployment.yaml
```

Verify:

```bash
kubectl rollout status deployment/webapp --timeout=300s
kubectl get deployment webapp
kubectl get pods -l app=webapp
kubectl logs deployment/webapp --tail=50
```

## Accessing the Applications

Run each port-forward command in a separate terminal.

### Jenkins

```bash
kubectl port-forward service/jenkins 8080:8080
```

URL: http://localhost:8080

### Nexus

```bash
kubectl port-forward service/nexus 8081:8081
```

URL: http://localhost:8081

### Spring Boot Webapp

```bash
kubectl port-forward service/webapp 8082:8080
```

URL: http://localhost:8082

Expected response:

Hello World from Kubernetes!

### MySQL Connection Test

URL: http://localhost:8082/db

Expected response:

MySQL connection successful! Database: finaldb

The database endpoint executes a SQL query to verify
that the application can communicate with MySQL.

## Task 5 - Jenkins Pipeline Setup

On a new installation, Jenkins and Nexus require
initial administrator configuration.

Retrieve the initial Jenkins password:

```bash
kubectl exec deployment/jenkins -- \
    cat /var/jenkins_home/secrets/initialAdminPassword
```

Complete the Jenkins setup and install suggested plugins,
including Git, Pipeline, and Credentials Binding.

Retrieve the initial Nexus password:

```bash
kubectl exec deployment/nexus -- \
    cat /nexus-data/admin.password
```

The Nexus initial password file is removed after
initial setup.

### Nexus Repository Configuration

Create a repository with the following settings:

- Recipe: raw (hosted)
- Name: final-k8s-artifacts
- Blob store: default
- Deployment policy: Allow redeploy

Internal repository URL:

http://nexus:8081/repository/final-k8s-artifacts/

### Jenkins Credentials

Create a Username with Password credential in Jenkins.

- Credential ID: nexus-credentials
- Username: Nexus account username
- Password: Nexus account password

The Nexus password is stored in Jenkins credentials
and is not hardcoded in the Jenkinsfile.

### Jenkins Job Configuration

Create a Pipeline job named Final-Kubernetes-Pipeline.

- Definition: Pipeline script from SCM
- SCM: Git
- Repository URL:
  https://github.com/cantfindchris/springboot-jenkins-demo.git
- Branch Specifier: */final-k8s
- Script Path: Jenkinsfile

Click Build Now to execute the pipeline.

### Pipeline Stages

1. Checkout
2. Build Spring Boot JAR
3. Archive JAR Artifact
4. Upload JAR to Nexus

Generated artifact:

springboot-jenkins-demo-0.0.1-SNAPSHOT.jar

The generated JAR can be viewed in Jenkins build
artifacts and in the final-k8s-artifacts Nexus repository.

## Task 10 - Automated Shell Script

Check shell syntax:

```bash
bash -n deploy.sh
```

Execute:

```bash
chmod +x deploy.sh
./deploy.sh
```

Expected final message:

DEPLOYMENT COMPLETED SUCCESSFULLY!

The script automates Kubernetes infrastructure and
webapp deployment. Initial Jenkins and Nexus account,
repository, credentials, and pipeline setup must be
completed separately on a new cluster.

## Final Verification

```bash
kubectl get nodes
kubectl get configmaps
kubectl get deployments
kubectl get pods
kubectl get services
kubectl get endpointslices
kubectl get pv
kubectl get pvc
```

All four application deployments should be ready.
All three persistent volume claims should be bound.

## Stopping the Project

Stop Minikube without deleting persistent data:

```bash
minikube stop -p final-k8s
```

Restart the existing cluster:

```bash
minikube start -p final-k8s
```

## Security and Testing Notes

The MySQL ConfigMap contains disposable development
credentials for this academic project, as required
by the assignment.

Production environments should use Kubernetes Secrets
instead of ConfigMaps for confidential passwords.

Administrator passwords and GitHub tokens should not
be committed to GitHub.

Automated Maven tests are skipped during the build.
Application functionality and database connectivity
are verified manually through the webapp endpoints.

## Conclusion

This project demonstrates source code management,
automated application builds, artifact management,
containerization, Kubernetes deployments, persistent
storage, service communication, database connectivity,
and automated infrastructure deployment.
