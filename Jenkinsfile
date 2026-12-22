
node {
    stage('SCM') {
        checkout scm
    }

    stage('CodeBuild)') {
        sh '''
            rm -rf node-store
            mkdir -p node-store/api-gateway
            npm install
            npm run build --if-present
            cp package.json node-store/api-gateway/
        '''
    }

    stage('SonarQube Analysis') {
        def scannerHome = tool 'SonarScanner'

        withSonarQubeEnv() {
            sh "${scannerHome}/bin/sonar-scanner"
        }
    }

    stage('Quality-Gates') {
        waitForQualityGate abortPipeline: true, credentialsId: 'sonar-token'
    }

    stage('Upload to S3') {
        sh '''
            aws s3 cp node-store/api-gateway/ \
            s3://muralitej3/build-${BUILD_NUMBER}/api-gateway/ \
            --recursive --region us-east-1
        '''
    }

    stage('Build-Images') {
        sh 'docker build -t apigatewayimage:v1 .'
    }

    stage('Trivy') {
        sh 'trivy image apigatewayimage:v1 > .apitxt'
    }

    stage('Tag-Push-Registry') {
        withDockerRegistry(
            credentialsId: 'Regestry',
            url: 'https://index.docker.io/v1/'
        ) {
            sh '''
                docker tag apigatewayimage:v1 chakalimurali/musicrepo:api
                docker push chakalimurali/musicrepo:api
            '''
        }
    }
}
