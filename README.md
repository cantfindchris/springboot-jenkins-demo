# Final Kubernetes Deployment

Christian Torres

## GitHub Repository

https://github.com/cantfindchris/springboot-jenkins-demo/tree/final-k8s

Branch: final-k8s

## Requirements

- Docker Desktop
- Minikube
- kubectl
- Java 21
- Git

The Maven Wrapper is included in the project.

Docker Desktop should have at least 10 GB of memory
allocated for the following Minikube setup.

## Container Images

- Jenkins: jenkins/jenkins:lts-jdk21
- Nexus: sonatype/nexus3:latest
- MySQL: mysql:8.4
- Webapp: final-k8s-webapp:v1
- Java: eclipse-temurin:21-jre
- BusyBox: busybox:1.37

## Run the Project

Start Docker Desktop and run these commands from
the project folder:

```bash
chmod +x deploy.sh
./deploy.sh
```

The script starts Minikube, builds the application,
deploys the YAML files, and checks the resources.

## Manual Setup

### Start Minikube

```bash
minikube start -p final-k8s --driver=docker \
    --cpus=4 --memory=8192 \
    --container-runtime=containerd

kubectl config use-context final-k8s
kubectl config set-context --current --namespace=default
kubectl get nodes
```

### ConfigMap

```bash
kubectl apply -f mysql-configmap.yaml
kubectl get configmap
```

### Persistent Volume

```bash
kubectl apply -f pv.yaml
kubectl get pv
```

### Persistent Volume Claim

```bash
kubectl apply -f pvc.yaml
kubectl get pvc
```

### Jenkins

```bash
kubectl apply -f jenkins-deployment.yaml
kubectl rollout status deployment/jenkins --timeout=600s
kubectl get pods -l app=jenkins
```

### Nexus

```bash
kubectl apply -f nexus-deployment.yaml
kubectl rollout status deployment/nexus --timeout=600s
kubectl get pods -l app=nexus
```

### MySQL

```bash
kubectl apply -f mysql-deployment.yaml
kubectl rollout status deployment/mysql --timeout=300s
kubectl get pods -l app=mysql
```

### Services

```bash
kubectl apply -f service.yaml
kubectl get services
kubectl get endpointslices
```

### Spring Boot Webapp

```bash
chmod +x mvnw
./mvnw clean package -DskipTests
ls -lh target/*.jar

minikube -p final-k8s image build -t final-k8s-webapp:v1 .

kubectl apply -f webapp-deployment.yaml
kubectl rollout status deployment/webapp --timeout=300s
kubectl get pods -l app=webapp
```

## Application URLs

Run each port-forward command in a separate terminal.

### Jenkins

```bash
kubectl port-forward service/jenkins 8080:8080
```

http://localhost:8080

### Nexus

```bash
kubectl port-forward service/nexus 8081:8081
```

http://localhost:8081

### Spring Boot Webapp

```bash
kubectl port-forward service/webapp 8082:8080
```

http://localhost:8082

Expected output: Hello World from Kubernetes!

### MySQL Connection

http://localhost:8082/db

Expected output: MySQL connection successful! Database: finaldb

## Jenkins and Nexus Setup

For a new installation, get the initial Jenkins password:

```bash
kubectl exec deployment/jenkins -- \
    cat /var/jenkins_home/secrets/initialAdminPassword
```

Complete the Jenkins setup and install suggested plugins.

Get the initial Nexus password:

```bash
kubectl exec deployment/nexus -- \
    cat /nexus-data/admin.password
```

Complete the Nexus setup and create a repository:

- Type: raw (hosted)
- Name: final-k8s-artifacts
- Blob store: default
- Deployment policy: Allow redeploy

In Jenkins, create a Username with Password credential
using the Nexus login.

Credential ID: nexus-credentials

Create a Pipeline job with the following settings:

- Name: Final-Kubernetes-Pipeline
- Definition: Pipeline script from SCM
- SCM: Git
- Repository: https://github.com/cantfindchris/springboot-jenkins-demo.git
- Branch: */final-k8s
- Script path: Jenkinsfile

Click Build Now.

The generated JAR will be available in Jenkins artifacts
and in the final-k8s-artifacts repository in Nexus.

## Check Resources

```bash
kubectl get configmaps
kubectl get deployments
kubectl get pods
kubectl get services
kubectl get endpointslices
kubectl get pv
kubectl get pvc
```

## Stop the Project

```bash
minikube stop -p final-k8s
```

## Restart the Project

```bash
minikube start -p final-k8s
```

## Notes

The MySQL ConfigMap contains local development credentials
for this assignment. Jenkins and Nexus passwords are not
included in the source code.

Maven tests are skipped during the build. The application
and database connection are tested using the webapp URLs.

Jenkins and Nexus require manual account and pipeline
setup when running on a new cluster.
