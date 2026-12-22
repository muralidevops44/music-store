
node {
    stage('SCM') {
        checkout scm
    }

    stage('Code-Build(catalog-service)') {
        sh '''
            mvn -B clean package -DskipTests
            rm -rf java-store
            mkdir -p java-store
            cp target/*.jar java-store/
        '''
    }

    stage('SonarQube Analysis') {
        def mvn = tool 'mymaven'

        withSonarQubeEnv() {
            sh """
                ${mvn}/bin/mvn clean verify \
                org.sonarsource.scanner.maven:sonar-maven-plugin:sonar \
                -Dsonar.projectKey=catalog-service \
                -Dsonar.projectName='catalog-service'
            """
        }
    }

    stage('Quality-Gates') {
        waitForQualityGate(
            abortPipeline: true, credentialsId: 'sonar-token'
        )
    }

    stage('Upload to S3') {
        sh '''
            aws s3 cp java-store/ \
            s3://chakalimuralitej3/build-${BUILD_NUMBER}/catalog-service/ \
            --recursive --region us-east-1
        '''
    }

    stage('Build-Images') {
        sh 'docker build -t catalogimage:v1 .'
    }

    stage('Trivy') {
        sh 'trivy image catalogimage:v1 > .catalogtxt'
    }

    stage('Tag-Push-Registry') {
        withDockerRegistry(
            credentialsId: 'Regestry',
            url: 'https://index.docker.io/v1/'
        ) {
            sh '''
                docker tag catalogimage:v1 chakalimurali/musicrepo:catalog
                docker push chakalimurali/musicrepo:catalog
            '''
        }
    }
}
