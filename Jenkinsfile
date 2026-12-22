pipeline {
    agent any

    stages {
        stage('CodeBuild') {
            steps {
                sh '''
                    rm -rf node-store
                    mkdir -p node-store/api-gateway
                    npm install
                    npm run build --if-present
                    cp package.json node-store/api-gateway/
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
                waitForQualityGate abortPipeline: true, credentialsId: 'sonar-token'
            }
        }

        stage('Upload to S3') {
            steps {
                sh '''
                    aws s3 cp node-store/api-gateway/ \
                        s3://devops-pushpa-app-bucket/build-${BUILD_NUMBER}/api-gateway/ \
                        --recursive --region us-east-1
                '''
            }
        }

        stage('Build-Images') {
            steps {
                sh 'docker build -t apigatewayimage:v1 .'
            }
        }

        stage('Trivy') {
            steps {
                sh 'trivy image apigatewayimage:v1 > .apitxt'
            }
        }

        stage('Tag-Push-Registry') {
            steps {
                withDockerRegistry(
                    credentialsId: 'Regestry',
                    url: 'https://index.docker.io/v1/'
                ) {
                    sh '''
                        docker tag apigatewayimage:v1 chakalimurali/musicrepo:api
                        docker push chakalimurali/musicrepo:api
                    '''
                }
            }
        }
    }
}
