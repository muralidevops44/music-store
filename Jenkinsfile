pipeline {
    agent any
    stages {
        stage('Code-Build') {
            steps {
                sh '''
                    bundle config set --local path 'vendor/bundle'
                    bundle install
                    ruby -c app.rb
                    rm -rf ruby-store
                    mkdir -p ruby-store
                    cp app.rb Gemfile Gemfile.lock config.ru Dockerfile ruby-store/
                '''
            }
        }
        stage('SonarQube Analysis') {
            steps {
                script {
                    def scannerHome = tool 'SonarScanner'

                    withSonarQubeEnv('mysonar') {
                        sh "${scannerHome}/bin/sonar-scanner -Dsonar.projectKey=payment-service -Dsonar.sources=. -Dsonar.exclusions=vendor/**,ruby-store/**"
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
                sh 'aws s3 cp ruby-store/ s3://devops-pushpa-app-bucket/build-${BUILD_NUMBER}/ruby/payment-service/ --recursive --region us-east-1'
            }
        }
        stage('Build-Images') {
            steps {
                sh 'docker build -t paymentimage:v1 .'
            }
        }
        stage('Trivy') {
            steps {
                sh 'trivy image paymentimage:v1 > .paymenttxt'
            }
        }
        stage('Tag-Push-Regestry') {
            steps {
                withDockerRegistry(credentialsId: 'Regestry', url: 'https://index.docker.io/v1/') {
                    sh '''
                        docker tag paymentimage:v1 chakalimurali/musicrepo:payment
                        docker push chakalimurali/musicrepo:payment
                    '''
                }
            }
        }
    }
}
