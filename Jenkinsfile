pipeline {
    agent any
    stages {
        stage('Code-Build(catalog-service)') {
            steps {
                sh '''
                    mvn -B clean package -DskipTests
                    rm -rf java-store
                    mkdir -p java-store
                    cp target/*.jar java-store/
                '''
            }
        }
        stage('Upload to S3') {
            steps {
                sh 'aws s3 cp java-store/ s3://chakalimuralitej3/build-${BUILD_NUMBER}/catalog-service/ --recursive --region us-east-1'
            }
        }
        stage('Build-Images') {
            steps {
                sh 'docker build -t catalogimage:v1 .'
            }
        }
        stage('Trivy') {
            steps {
                sh 'trivy image catalogimage:v1 > .catalogtxt'
            }
        }
        stage('Tag-Push-Regestry') {
            steps {
                withDockerRegistry(credentialsId: 'Regestry', url: 'https://index.docker.io/v1/') {
                    sh '''
                        docker tag catalogimage:v1 chakalimurali/musicrepo:catalog
                        docker push chakalimurali/musicrepo:catalog
                    '''
                }
            }
        }
    }
}
