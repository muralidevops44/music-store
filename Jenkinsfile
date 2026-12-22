node {
    stage('SCM') {
        checkout scm
    }

    stage('Code-Build(load-generator)') {
        sh '''
            rm -rf node-store
            mkdir -p node-store/load-generator
            npm install
            npm run build --if-present
            cp package.json node-store/load-generator/
        '''
    }

    stage('SonarQube Analysis') {
        def scannerHome = tool 'SonarScanner'

        withSonarQubeEnv('mysonar') {
            sh "${scannerHome}/bin/sonar-scanner -Dsonar.projectKey=load-generator -Dsonar.sources=. -Dsonar.exclusions=node_modules/**,node-store/**"
        }
    }

    stage('Quality-Gates') {
        waitForQualityGate abortPipeline: true, credentialsId: 'sonar-token'
    }

    stage('Upload to S3') {
        sh 'aws s3 cp node-store/load-generator/ s3://muralitej3/build-${BUILD_NUMBER}/load-generator/ --recursive --region us-east-1'
    }

    stage('Build-Images') {
        sh 'docker build -t loadimage:v1 .'
    }

    stage('Trivy') {
        sh 'trivy image loadimage:v1 > load.txt'
    }

    stage('Tag-Push-Registry') {
        withDockerRegistry(credentialsId: 'Regestry', url: 'https://index.docker.io/v1/') {
            sh '''
                docker tag loadimage:v1 chakalimurali/musicrepo:load
                docker push chakalimurali/musicrepo:load
            '''
        }
    }
}
