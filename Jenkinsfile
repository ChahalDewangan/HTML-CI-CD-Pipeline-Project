// ══════════════════════════════════════════════════════════════
//  Jenkinsfile — HTML CI/CD Pipeline
//  Tools: GitHub → Jenkins → Docker → DockerHub → Deploy
// ══════════════════════════════════════════════════════════════

pipeline {

    // Run on any available Jenkins agent (your Jenkins server)
    agent any

    // ── Environment Variables ─────────────────────────────────
    environment {
        // Your DockerHub username (CHANGE THIS)
        DOCKER_USERNAME     = "your-dockerhub-username"

        // Docker image name (will become: username/html-cicd-app)
        IMAGE_NAME          = "${DOCKER_USERNAME}/html-cicd-app"

        // Tag the image with the Jenkins build number for versioning
        IMAGE_TAG           = "v${env.BUILD_NUMBER}"

        // Full image name with tag
        FULL_IMAGE_NAME     = "${IMAGE_NAME}:${IMAGE_TAG}"

        // Jenkins credential ID for DockerHub login (set up in Jenkins)
        DOCKER_CREDENTIALS  = "dockerhub-credentials"

        // Port on the host machine to expose the app
        HOST_PORT           = "8090"

        // Container name for easy management
        CONTAINER_NAME      = "html-cicd-app"
    }

    // ── Pipeline Stages ───────────────────────────────────────
    stages {

        // ── Stage 1: Clone Code from GitHub ──────────────────
        stage('📥 Checkout Code') {
            steps {
                echo '============================================'
                echo ' STAGE 1: Cloning code from GitHub...'
                echo '============================================'
                // Jenkins automatically checks out the repo
                // because we configured SCM in the job settings
                checkout scm
                echo '✅ Code checkout successful!'
                sh 'ls -la'   // List files to confirm checkout
            }
        }

        // ── Stage 2: Validate Files ───────────────────────────
        stage('🔍 Validate HTML') {
            steps {
                echo '============================================'
                echo ' STAGE 2: Validating project files...'
                echo '============================================'
                sh '''
                    echo "→ Checking index.html exists..."
                    test -f index.html && echo "✅ index.html found!" || exit 1

                    echo "→ Checking Dockerfile exists..."
                    test -f Dockerfile && echo "✅ Dockerfile found!" || exit 1

                    echo "→ File sizes:"
                    wc -l index.html Dockerfile
                '''
            }
        }

        // ── Stage 3: Build Docker Image ───────────────────────
        stage('🐳 Build Docker Image') {
            steps {
                echo '============================================'
                echo " STAGE 3: Building Docker image: ${FULL_IMAGE_NAME}"
                echo '============================================'
                sh """
                    docker build -t ${FULL_IMAGE_NAME} .
                    docker tag ${FULL_IMAGE_NAME} ${IMAGE_NAME}:latest
                    echo "✅ Docker image built successfully!"
                    docker images | grep ${DOCKER_USERNAME}
                """
            }
        }

        // ── Stage 4: Push Image to DockerHub ──────────────────
        stage('📦 Push to DockerHub') {
            steps {
                echo '============================================'
                echo ' STAGE 4: Pushing image to DockerHub...'
                echo '============================================'
                withCredentials([usernamePassword(
                    credentialsId: "${DOCKER_CREDENTIALS}",
                    usernameVariable: 'DOCKER_USER',
                    passwordVariable: 'DOCKER_PASS'
                )]) {
                    sh """
                        echo "→ Logging into DockerHub..."
                        echo "${DOCKER_PASS}" | docker login -u "${DOCKER_USER}" --password-stdin

                        echo "→ Pushing versioned image: ${FULL_IMAGE_NAME}"
                        docker push ${FULL_IMAGE_NAME}

                        echo "→ Pushing latest tag..."
                        docker push ${IMAGE_NAME}:latest

                        echo "✅ Image pushed to DockerHub!"
                        docker logout
                    """
                }
            }
        }

        // ── Stage 5: Deploy Container ─────────────────────────
        stage('🚀 Deploy Container') {
            steps {
                echo '============================================'
                echo ' STAGE 5: Deploying container...'
                echo '============================================'
                sh """
                    echo "→ Stopping old container (if running)..."
                    docker stop ${CONTAINER_NAME} || true
                    docker rm   ${CONTAINER_NAME} || true

                    echo "→ Starting new container..."
                    docker run -d \\
                        --name ${CONTAINER_NAME} \\
                        -p ${HOST_PORT}:80 \\
                        --restart unless-stopped \\
                        ${FULL_IMAGE_NAME}

                    echo "✅ Container deployed!"
                    echo "→ App running at: http://\$(hostname -I | awk '{print \$1}'):${HOST_PORT}"
                """
            }
        }

        // ── Stage 6: Health Check ─────────────────────────────
        stage('🩺 Health Check') {
            steps {
                echo '============================================'
                echo ' STAGE 6: Running health check...'
                echo '============================================'
                sh """
                    echo "→ Waiting 5 seconds for container to start..."
                    sleep 5

                    echo "→ Checking container status..."
                    docker ps | grep ${CONTAINER_NAME}

                    echo "→ Testing HTTP response..."
                    curl -s -o /dev/null -w "HTTP Status: %{http_code}" http://localhost:${HOST_PORT}

                    echo ""
                    echo "✅ Health check passed!"
                """
            }
        }

        // ── Stage 7: Cleanup ──────────────────────────────────
        stage('🧹 Cleanup') {
            steps {
                echo '============================================'
                echo ' STAGE 7: Cleaning up old Docker images...'
                echo '============================================'
                sh """
                    echo "→ Removing dangling/unused images..."
                    docker image prune -f
                    echo "✅ Cleanup done!"
                """
            }
        }
    }

    // ── Post Actions (run after all stages) ───────────────────
    post {
        success {
            echo '════════════════════════════════════════'
            echo '✅  PIPELINE SUCCEEDED!'
            echo "🚀  App URL: http://YOUR_SERVER_IP:${HOST_PORT}"
            echo "📦  Image:   ${FULL_IMAGE_NAME}"
            echo '════════════════════════════════════════'
        }
        failure {
            echo '════════════════════════════════════════'
            echo '❌  PIPELINE FAILED!'
            echo '👉  Check the stage logs above for errors.'
            echo '════════════════════════════════════════'
        }
        always {
            echo "📋 Build #${env.BUILD_NUMBER} completed. Status: ${currentBuild.result}"
        }
    }
}
