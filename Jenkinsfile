pipeline {
    agent any

    environment {
        NODE_ENV           = 'production'

        // Credentials defined in Jenkins (Manage Jenkins -> Credentials)
        // Using credentials() function call fixes the Groovy compilation error
        DB_PASSWORD        = credentials('DB_PASSWORD')
        DB_USER            = credentials('DB_USER')
        DB_NAME            = credentials('DB_NAME')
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
                bat "docker compose build"
            }
        }

        stage('SmokeTest') {
            steps {
                echo 'Running connectivity smoke test...'
                bat "docker compose up -d"
                echo 'Waiting for services to be healthy...'
                bat "ping 127.0.0.1 -n 15 >nul"
                echo 'Pushing schema to database...'
                bat "docker exec notipoli-api npx prisma db push"
                echo 'Testing connectivity: frontend -> backend -> /api/news'
                bat 'curl -sSf http://localhost/api/news || exit /b 1'
                echo '✅ Connectivity test PASSED'
            }
        }
    }

    post {
        always {
            echo 'Cleaning up containers...'
            bat "docker compose down"
        }
    }
}
