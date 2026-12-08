pipeline {
    agent any

    environment {
        NODE_ENV           = 'production'

        // Credentials defined in Jenkins (Manage Jenkins -> Credentials)
        // Using credentials() function call fixes the Groovy compilation error
        DB_PASSWORD        = credentials('DB_PASSWORD')
        JWT_SECRET         = credentials('JWT_SECRET')
        JWT_REFRESH_SECRET = credentials('JWT_REFRESH_SECRET')
    }

    stages {
        stage('Checkout') {
            steps {
                echo 'Checking out source code...'
                checkout scm
            }
        }

        stage('Build') {
            steps {
                echo 'Building Docker images with Docker Compose...'
                sh "docker compose build"
            }
        }

        stage('SmokeTest') {
            steps {
                echo 'Running connectivity smoke test...'
                sh "docker compose up -d"
                echo 'Waiting for network and services to be ready...'
                sh "sleep 30"
                sh "docker network ls | grep notipoli-net || docker network inspect notipoli-net 2>/dev/null"
                echo 'Pushing schema to database...'
                sh "docker exec notipoli-api npx prisma db push"
                echo 'Testing connectivity: frontend -> backend -> /api/news (from inside notipoli-net)'
                sh '''
                sleep 5
                docker run --rm --network notipoli-net curlimages/curl:latest \
                  sh -c 'for i in {1..10}; do curl -sSf http://backend:3000/api/news && exit 0 || sleep 2; done; exit 1'
                '''
                echo '✅ Connectivity test PASSED'
            }
        }
    }

    post {
        always {
            echo 'Cleaning up containers...'
            sh "docker compose down"
        }
    }
}
