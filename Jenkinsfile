pipeline {
    agent any

    environment {
        IMAGE_NAME = "static-site"
        CONTAINER_NAME = "static-site-container"
        STATUS_FILE = "build_status.txt"
        GMAIL_USER = credentials('gmail_user')  // Jenkins credential ID
        GMAIL_PASS = credentials('gmail_pass')  // Jenkins credential ID
        CHAT_WEBHOOK = credentials('google_chat_webhook') // Jenkins credential ID
    }

    stages {
        stage('Build Docker Image') {
            steps {
                script {
                    echo "Building Docker image..."
                    sh "docker build -t ${IMAGE_NAME} ."
                }
            }
        }

        stage('Run Docker Container') {
            steps {
                script {
                    echo "Running container..."
                    // Stop old container if running
                    sh "docker rm -f ${CONTAINER_NAME} || true"
                    sh "docker run -d -p 8080:80 --name ${CONTAINER_NAME} ${IMAGE_NAME}"
                }
            }
        }

        stage('Log Build Status') {
            steps {
                script {
                    echo "Logging build status..."
                    def status = "Build completed successfully on ${new Date()}"
                    writeFile file: "${STATUS_FILE}", text: status
                    archiveArtifacts artifacts: "${STATUS_FILE}", onlyIfSuccessful: true
                }
            }
        }

        stage('Send Gmail Notification') {
            steps {
                script {
                    emailext (
                        subject: "Jenkins Build Successful: ${env.JOB_NAME}",
                        body: "The build for job ${env.JOB_NAME} completed successfully.\nCheck the server at http://localhost:8080",
                        to: "your_email@gmail.com"
                    )
                }
            }
        }

        stage('Notify Google Chat') {
            steps {
                script {
                    def message = """{
                        "text": "✅ Jenkins build successful for ${env.JOB_NAME}! Visit: http://localhost:8080"
                    }"""
                    sh """
                        curl -X POST -H 'Content-Type: application/json' \
                        -d '${message}' ${CHAT_WEBHOOK}
                    """
                }
            }
        }
    }

    post {
        failure {
            script {
                def failMessage = "❌ Jenkins build failed for ${env.JOB_NAME}"
                writeFile file: "${STATUS_FILE}", text: failMessage
                sh """
                    curl -X POST -H 'Content-Type: application/json' \
                    -d '{"text": "${failMessage}"}' ${CHAT_WEBHOOK}
                """
            }
        }
    }
}
