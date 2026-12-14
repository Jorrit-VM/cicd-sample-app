// Declaratieve pipeline voor de sample-app (labo 2.7)
// Build -> staging (Docker op infra010) -> test -> productie (dmz010) -> test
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
        IMAGE       = "sampleapp:${env.BUILD_NUMBER}"   // elke build een eigen tag
        PROD_HOST   = '192.0.2.10'                      // dmz010 (productie)
        DOCKER_PROD = 'ssh://deploy@192.0.2.10'         // Docker van dmz010, via SSH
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

        stage('Deploy to production') {
            steps {
                sshagent(credentials: ['dmz010-deploy']) {
                    sh '''
                        # Host key van dmz010 één keer vertrouwen (anders vraagt ssh "yes/no?")
                        mkdir -p ~/.ssh
                        ssh-keygen -F "$PROD_HOST" >/dev/null \
                          || ssh-keyscan -t ed25519 "$PROD_HOST" >> ~/.ssh/known_hosts

                        # Exact het geteste image naar dmz010 overbrengen
                        docker save "$IMAGE" | docker -H "$DOCKER_PROD" load

                        # Container vervangen: luistert ENKEL op 127.0.0.1 (nginx doet https)
                        docker -H "$DOCKER_PROD" rm -f sampleapp || true
                        docker -H "$DOCKER_PROD" run -d --name sampleapp \
                          --restart unless-stopped \
                          -p 127.0.0.1:5050:5050 \
                          "$IMAGE"

                        # Oude, ongebruikte images op productie opruimen
                        docker -H "$DOCKER_PROD" image prune -f
                    '''
                }
            }
        }

        stage('Smoke test production') {
            steps {
                sh '''
                    docker run --rm curlimages/curl:latest \
                      --fail --silent --show-error --insecure \
                      --retry 10 --retry-connrefused --retry-delay 2 \
                      https://sample.infra.lan/ \
                    | grep "You are calling me from"
                '''
            }
        }
    }

    post {
        success { echo "Staging: http://172.16.0.10:5050 -- Productie: https://sample.infra.lan" }
        failure { echo "Pipeline mislukt -- bekijk de Console Output" }
    }
}