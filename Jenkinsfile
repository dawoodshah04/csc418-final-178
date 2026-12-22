
pipeline {
    agent any

    environment {
        APP_NAME = 'shopcalc-178'
        IMAGE = "shopcalc-178:${BUILD_NUMBER}"
        REG_NO = '178'
        APP_PORT = '8178'
    }

    options {
        skipDefaultCheckout()
        timeout(time: 25, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '5'))
    }

    triggers {
        pollSCM('H/2 * * * *')
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build') {
            steps {
                sh 'mvn -B clean compile'
            }
        }

        stage('Test') {
            steps {
                sh 'mvn -B test'
            }
            post {
                always {
                    junit 'target/surefire-reports/*.xml'
                }
            }
        }

        stage('Package') {
            steps {
                sh 'mvn -B -DskipTests package'
                archiveArtifacts(
                    artifacts: 'target/shopcalc.jar',
                    fingerprint: true
                )
            }
        }

        stage('Docker Build') {
            steps {
                sh 'docker build -t $IMAGE .'
            }
        }

        stage('Approval') {
            options {
                timeout(time: 5, unit: 'MINUTES')
            }
            steps {
                input message: "Deploy build #${BUILD_NUMBER}?",
                      ok: 'Deploy'
            }
        }

        stage('Deploy') {
            steps {
                sh '''
                    docker rm -f $APP_NAME || true

                    docker run -d \
                      --restart unless-stopped \
                      --name $APP_NAME \
                      -p 8178:8080 \
                      -e REG_NO=$REG_NO \
                      -e APP_PORT=8080 \
                      -e BUILD_NO=$BUILD_NUMBER \
                      $IMAGE
                '''
            }
        }

        stage('Smoke Test') {
            steps {
                sh '''
                    sleep 8

                    echo "Testing score(5) = 54"
                    RESULT1=$(curl -fsS \
                      "http://localhost:8178/score?x=5")
                    test "$RESULT1" = "54"

                    echo "Testing score(0) = 9"
                    RESULT2=$(curl -fsS \
                      "http://localhost:8178/score?x=0")
                    test "$RESULT2" = "9"

                    echo "Both smoke tests passed"
                '''
            }
        }
    }

    post {
        success {
            echo "SUCCESS: ${IMAGE} deployed on port ${APP_PORT}"
        }

        failure {
            echo 'FAILED: Check the failed pipeline stage and console output.'
        }

        always {
            sh 'docker image prune -f || true'
        }
    }
}
