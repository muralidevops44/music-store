pipeline {
    agent any
    stages {
        stage('Code-Build') {
            steps {
                sh '''
                    rm -rf node-store
                    mkdir -p node-store/frontend
                    npm install
                    npm run build --if-present
                    cp package.json node-store/frontend/
                '''
            }
        }
        stage('SonarQube Analysis') {
            steps {
                script {
                    def scannerHome = tool 'SonarScanner'

                    withSonarQubeEnv('mysonar') {
                        sh "${scannerHome}/bin/sonar-scanner -Dsonar.projectKey=api-gateway -Dsonar.sources=. -Dsonar.exclusions=node_modules/**,node-store/**"
                    }
                }
            }
        }
        stage('Quality-Gates') {
            steps {
                waitForQualityGate abortPipeline: true, credentialsId: 'sonar-id'
            }
        }
        stage('Upload to S3') {
            steps {
                sh 'aws s3 cp node-store/frontend/ s3://devops-pushpa-app-bucket/build-${BUILD_NUMBER}/frontend/ --recursive --region us-east-1'
            }
        }
        stage('Build-Images') {
            steps {
                sh 'docker build -t frontendimage .'
            }
        }
        stage('Trivy') {
            steps {
                sh 'trivy image frontendimage > .frontendtxt'
            }
        }
        stage('Tag-Push-Regestry') {
            steps {
                withDockerRegistry(credentialsId: 'Regestry') {
                    sh '''
                        docker tag frontendimage chakalimurali/musicrepo:frontend
                        docker push chakalimurali/musicrepo:frontend
                    '''
                }
            }
        }
    }
}
