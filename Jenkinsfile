// Declaratieve pipeline voor de sample-app (labo 2.7)
// Build -> deploy naar staging (Docker op infra010) -> test
pipeline {
    agent any

    options {
        disableConcurrentBuilds()          // nooit 2 builds tegelijk
        timeout(time: 15, unit: 'MINUTES') // build die hangt wordt afgebroken
    }

    triggers {
        pollSCM('H/5 * * * *')             // elke ~5 min: nieuwe commits op GitHub?
    }

    environment {
        IMAGE = "sampleapp:${env.BUILD_NUMBER}"   // elke build een eigen tag
    }

    stages {
        stage('Build') {
            steps {
                sh 'docker build -t "$IMAGE" .'
            }
        }

        stage('Deploy to staging') {
            steps {
                sh '''
                    docker rm -f sampleapp-staging || true
                    docker run -d --name sampleapp-staging \
                      --restart unless-stopped \
                      -p 5050:5050 "$IMAGE"
                '''
            }
        }

        stage('Test staging') {
            steps {
                sh '''
                    docker run --rm --network container:sampleapp-staging \
                      curlimages/curl:latest \
                      --fail --silent --show-error \
                      --retry 10 --retry-connrefused --retry-delay 2 \
                      http://localhost:5050/ \
                    | grep "You are calling me from"
                '''
            }
        }
    }

    post {
        success { echo "Staging OK: http://172.16.0.10:5050" }
        failure { echo "Pipeline mislukt -- bekijk de Console Output" }
    }
}