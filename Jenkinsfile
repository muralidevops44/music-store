pipeline {
    agent any

    stages {
        stage('Code-Build') {
            steps {
                sh '''
                    rm -rf out bin obj dotnet-store .sonarqube
                    dotnet restore
                    dotnet publish -c Release -o out
                    mkdir -p dotnet-store
                    cp -r out/. dotnet-store/
                '''
            }
        }

        stage('SonarQube Analysis') {
            steps {
                withSonarQubeEnv('mysonar') {
                    sh '''
                        dotnet tool update --global dotnet-sonarscanner
                        export PATH="$PATH:$HOME/.dotnet/tools"

                        dotnet sonarscanner begin /k:"inventory-service" \
                            /d:sonar.host.url="$SONAR_HOST_URL" \
                            /d:sonar.token="$SONAR_AUTH_TOKEN"
                        dotnet build --no-incremental
                        dotnet sonarscanner end /d:sonar.token="$SONAR_AUTH_TOKEN"
                    '''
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
                    aws s3 cp dotnet-store/ \
                        s3://chakalidevops-pushpa-app-bucket2/build-${BUILD_NUMBER}/inventory-service/ \
                        --recursive --region us-east-1
                '''
            }
        }

        stage('Build-Images') {
            steps {
                sh 'docker build -t inventoryimage:v1 .'
            }
        }

        stage('Trivy') {
            steps {
                sh 'trivy image inventoryimage:v1 > inventory.txt'
            }
        }

        stage('Tag-Push-Registry') {
            steps {
                withDockerRegistry(credentialsId: 'Regestry', url: 'https://index.docker.io/v1/') {
                    sh '''
                        docker tag inventoryimage:v1 chakalimurali/musicrepo:inventory
                        docker push chakalimurali/musicrepo:inventory
                    '''
                }
            }
        }
    }
}
