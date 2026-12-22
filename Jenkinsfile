pipeline {
    agent any
    stages {
        stage('Code-Build(inventory-service)') {
            steps {
                sh '''
                    dotnet restore
                    dotnet publish -c Release -o out
                    rm -rf dotnet-store
                    mkdir -p dotnet-store
                    cp -r out/. dotnet-store/
                '''
            }
        }
        stage('Upload to S3') {
            steps {
                sh 'aws s3 cp dotnet-store/ s3://chakalimuralitej32/build-${BUILD_NUMBER}/inventory-service/ --recursive --region us-east-1'
            }
        }
        stage('Build-Images') {
            steps {
                sh 'docker build -t inventoryimage:v1 .'
            }
        }
        stage('Trivy') {
            steps {
                sh 'trivy image inventoryimage:v1 > .inventorytxt'
            }
        }
        stage('Tag-Push-Regestry') {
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
