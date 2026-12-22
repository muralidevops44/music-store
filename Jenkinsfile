pipeline {
    agent any

    stages {
        stage('Code-Build') {
            steps {
                sh '''
                    rm -rf venv
                    python3 -m venv venv
                    . venv/bin/activate
                    python -m pip install -r requirements.txt
                    python -m py_compile main.py
                    rm -rf python-store
                    mkdir -p python-store
                    cp main.py requirements.txt Dockerfile python-store/
                '''
            }
        }

        stage('SonarQube Analysis') {
            steps {
                script {
                    def scannerHome = tool 'SonarScanner'

                    withSonarQubeEnv('mysonar') {
                        sh "${scannerHome}/bin/sonar-scanner -Dsonar.projectKey=order-service -Dsonar.sources=. -Dsonar.exclusions=venv/**,python-store/**"
                    }
                }
            }
        }

        stage('Quality-Gates') {
            steps {
                waitForQualityGate abortPipeline: true, credentialsId: 'sonar-token'
            }
        }

        stage('Upload to S3') {
            steps {
                sh 'aws s3 cp python-store/ s3://chakalimuralitej32/build-${BUILD_NUMBER}/python/ord
