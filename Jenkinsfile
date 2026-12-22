pipeline {
    agent any
    stages {
        stage('Code-Build(shipping-service)') {
            steps {
                sh '''
                    python3 -m venv venv
                    . venv/bin/activate
                    pip install -r requirements.txt
                    python -m py_compile main.py
                    rm -rf python-store
                    mkdir -p python-store
                    cp main.py requirements.txt Dockerfile python-store/
                '''
            }
        }
        stage('Upload to S3') {
            steps {
                sh 'aws s3 cp python-store/ s3://chakalimuralitej32/build-${BUILD_NUMBER}/python/shipping-service/ --recursive --region us-east-1'
            }
        }
        stage('Build-Images') {
            steps {
                sh 'docker build -t shippingimage:v1 .'
            }
        }
        stage('Trivy') {
            steps {
                sh 'trivy image shippingimage:v1 > .shippingtxt'
            }
        }
        stage('Tag-Push-Regestry') {
            steps {
                withDockerRegistry(credentialsId: 'Regestry', url: 'https://index.docker.io/v1/') {
                    sh '''
                        docker tag shippingimage:v1 chakalimurali/musicrepo:shipping
                        docker push chakalimurali/musicrepo:shipping
                    '''
                }
            }
        }
    }
}
