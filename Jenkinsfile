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
                echo 'Waiting for services to be healthy...'
                sh "sleep 15"
                echo 'Pushing schema to database...'
                sh "docker exec notipoli-api npx prisma db push"
                echo 'Testing connectivity: frontend -> backend -> /api/news'
                echo 'Waiting for backend service to be ready...'
                sh 'for i in {1..30}; do docker ps --format "{{.Names}}" | grep -q notipoli-api && break || sleep 1; done'
                sh 'curl -sSf http://backend:3000/api/news || echo "Retrying curl..." && sleep 2 && curl -sSf http://backend:3000/api/news || exit 1'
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
