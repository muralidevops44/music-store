pipeline {
    agent any

    stages {
        stage('Code-Build') {
            steps {
                sh '''
                    rm -rf node-store
                    mkdir -p node-store/cart-service
                    npm install
                    npm run build --if-present
                    cp package.json node-store/cart-service/
                '''
            }
        }

        stage('SonarQube Analysis') {
            steps {
                script {
                    def scannerHome = tool 'SonarScanner'

                    withSonarQubeEnv('mysonar') {
                        sh "${scannerHome}/bin/sonar-scanner -Dsonar.projectKey=cart-service -Dsonar.sources=. -Dsonar.exclusions=node_modules/**,node-store/**"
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
                sh 'aws s3 cp node-store/cart-service/ s3://devops-pushpa-app-bucket/build-${BUILD_NUMBER}/cart-service/ --recursive --region us-east-1'
            }
        }

        stage('Build-Images') {
            steps {
                sh 'docker build -t cartimage:v1 .'
            }
        }

        stage('Trivy') {
            steps {
                sh 'trivy image cartimage:v1 > cart.txt'
            }
        }

        stage('Tag-Push-Registry') {
            steps {
                withDockerRegistry(credentialsId: 'Regestry', url: 'https://index.docker.io/v1/') {
                    sh '''
                        docker tag cartimage:v1 chakalimurali/musicrepo:cart
                        docker push chakalimurali/musicrepo:cart
                    '''
                }
            }
        }
    }
}
