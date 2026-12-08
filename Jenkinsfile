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
                sh "sleep 30"
                echo 'Pushing schema to database...'
                sh "docker exec notipoli-api npx prisma db push"
                echo 'Testing connectivity: verify backend is listening on port 3000...'
                sh '''
                for i in {1..10}; do
                  if docker exec notipoli-api sh -c "nc -zv backend 3000 2>&1" | grep -iq "open"; then
                    echo "Port 3000 is open"
                    break
                  fi
                  echo "Port check attempt $i failed, retrying..."
                  sleep 2
                done
                echo 'Testing HTTP endpoint /api/news...'
                docker exec notipoli-api wget -qO- http://backend:3000/api/news || exit 1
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
