pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build Spring Boot JAR') {
            steps {
                sh 'chmod +x mvnw'
                sh './mvnw clean package'
            }
        }

        stage('Archive JAR Artifact') {
            steps {
                archiveArtifacts artifacts: 'target/*.jar', fingerprint: true
            }
        }

        stage('Upload JAR to Nexus') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'nexus-credentials',
                    usernameVariable: 'NEXUS_USER',
                    passwordVariable: 'NEXUS_PASS'
                )]) {
                    sh '''
                        curl --fail --show-error \
                          --user "$NEXUS_USER:$NEXUS_PASS" \
                          --upload-file target/springboot-jenkins-demo-0.0.1-SNAPSHOT.jar \
                          http://nexus:8081/repository/maven-snapshots/com/example/springboot-jenkins-demo/0.0.1-SNAPSHOT/springboot-jenkins-demo-0.0.1-SNAPSHOT.jar
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'Spring Boot JAR built and uploaded to Nexus successfully!'
        }
        failure {
            echo 'Pipeline failed. Check the Console Output.'
        }
    }
}

