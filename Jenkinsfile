node {
    stage('SCM') {
        checkout scm
    }
    stages {
        stage('Code-Build(order-service)') {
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
        stage('SonarQube Analysis') {
            def scannerHome = tool 'SonarScanner';
            withSonarQubeEnv(mysonar) {
                sh "${scannerHome}/bin/sonar-scanner"
            }
        }
        stage('Quality-Gates') {
            waitForQualityGate abortPipeline: true, credentialsId: 'sonar-token'
        }
        stage('Upload to S3') {
            steps {
                sh 'aws s3 cp python-store/ s3://chakalimuralitej32/build-${BUILD_NUMBER}/python/order-service/ --recursive --region us-east-1'
            }
        }
        stage('Build-Images') {
            steps {
                sh 'docker build -t orderimage:v1 .'
            }
        }
        stage('Trivy') {
            steps {
                sh 'trivy image orderimage:v1 > .ordertxt'
            }
        }
        stage('Tag-Push-Regestry') {
            steps {
                withDockerRegistry(credentialsId: 'Regestry', url: 'https://index.docker.io/v1/') {
                    sh '''
                        docker tag orderimage:v1 chakalimurali/musicrepo:order
                        docker push chakalimurali/musicrepo:order
                    '''
                }
            }
        }
    }
}
