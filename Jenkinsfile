node {
  stage('SCM') {
    checkout scm
  }
    stages {
        stage('Code-Build(load-generator)') {
            steps {
                sh '''
                    rm -rf node-store
                    mkdir -p node-store/load-generator
                    npm install
                    npm run build --if-present
                    cp package.json node-store/load-generator/
                '''
            }
        }
        stage('SonarQube Analysis') {
    def scannerHome = tool 'SonarScanner';
    withSonarQubeEnv() {
      sh "${scannerHome}/bin/sonar-scanner"
    }
  }
        stage('Quality-Gates') {
    waitForQualityGate abortPipeline: true, credentialsId: 'sonar-token'
  }
        stage('Upload to S3') {
            steps {
                sh 'aws s3 cp node-store/load-generator/ s3://muralitej3/build-${BUILD_NUMBER}/load-generator/ --recursive --region us-east-1'
            }
        }
        stage('Build-Images') {
            steps {
                sh 'docker build -t loadimage:v1 .'
            }
        }
        stage('Trivy') {
            steps {
                sh 'trivy image loadimage:v1 > .loadtxt'
            }
        }
        stage('Tag-Push-Regestry') {
            steps {
                withDockerRegistry(credentialsId: 'Regestry', url: 'https://index.docker.io/v1/') {
                    sh '''
                        docker tag loadimage:v1 chakalimurali/musicrepo:load
                        docker push chakalimurali/musicrepo:load
                    '''
                }
            }
        }
    }
}
