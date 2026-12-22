node {
    stage('SCM') {
        checkout scm
    }

    stage('Code-Build') {
        sh '''
            rm -rf python-store
                mkdir python-store
                for s in order-service shipping-service; do
                  pip3 install -r services/$s/requirements.txt
                  mkdir -p python-store/$s
                  cp services/$s/requirements.txt python-store/$s/
                done
        '''
    }

    stage('SonarQube Analysis') {
        def scannerHome = tool 'SonarScanner'

        withSonarQubeEnv() {
            sh "${scannerHome}/bin/sonar-scanner -Dsonar.projectKey=order-service -Dsonar.sources=. -Dsonar.exclusions=venv/**,python-store/**"
        }
    }

    stage('Quality-Gates') {
        waitForQualityGate abortPipeline: true, credentialsId: 'sonar-token'
    }

    stage('Upload to S3') {
        sh 'aws s3 cp python-store/ s3://chakalimuralitej32/build-${BUILD_NUMBER}/python/order-service/ --recursive --region us-east-1'
    }

    stage('Build-Images') {
        sh 'docker build -t orderimage:v1 .'
    }

    stage('Trivy') {
        sh 'trivy image orderimage:v1 > .ordertxt'
    }

    stage('Tag-Push-Regestry') {
        withDockerRegistry(credentialsId: 'Regestry', url: 'https://index.docker.io/v1/') {
            sh '''
                docker tag orderimage:v1 chakalimurali/musicrepo:order
                docker push chakalimurali/musicrepo:order
            '''
        }
    }
}
