pipeline {
    agent any
    stages {
        stage('Code-Build(frontend)') {
            steps {
                sh '''
                    rm -rf node-store
                    mkdir -p node-store/frontend
                    npm install
                    npm run build --if-present
                    cp -r package.json server.js public node-store/frontend/
                '''
            }
        }
        stage('SonarQube Analysis') {
            steps {
                script {
                    def scannerHome = tool 'SonarScanner'
                    withSonarQubeEnv() {
                        sh "${scannerHome}/bin/sonar-scanner"
                    }
                }
            }
        }
        stage('Upload to S3') {
            steps {
                sh 'aws s3 cp node-store/frontend/ s3://muralitej3/build-${BUILD_NUMBER}/frontend/ --recursive --region us-east-1'
            }
        }
        stage('Build-Images') {
            steps {
                sh 'docker build -t frontendimage:v1 .'
            }
        }
        stage('Trivy') {
            steps {
                sh 'trivy image frontendimage:v1 > .frontendtxt'
            }
        }
        stage('Tag-Push-Regestry') {
            steps {
                withDockerRegistry(credentialsId: 'Regestry', url: 'https://index.docker.io/v1/') {
                    sh '''
                        docker tag frontendimage:v1 chakalimurali/musicrepo:frontend
                        docker push chakalimurali/musicrepo:frontend
                    '''
                }
            }
        }
    }
}
