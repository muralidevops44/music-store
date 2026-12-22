
node {
    stage('SCM') {
        checkout scm
    }

    stage('Code-Build(inventory-service)') {
        sh '''
            dotnet restore
            dotnet publish -c Release -o out
            rm -rf dotnet-store
            mkdir -p dotnet-store
            cp -r out/. dotnet-store/
        '''
    }
    stage('SonarQube Analysis') {
    def scannerHome = tool 'SonarScanner for .NET'
    withSonarQubeEnv() {
        sh "dotnet ${scannerHome}/SonarScanner.MSBuild.dll begin /k:\"inventory-service\""
        sh "dotnet build --no-incremental"
        sh "dotnet ${scannerHome}/SonarScanner.MSBuild.dll end"
    }
}

    stage('Upload to S3') {
        sh '''
            aws s3 cp dotnet-store/ \
            s3://chakalimuralitej32/build-${BUILD_NUMBER}/inventory-service/ \
            --recursive --region us-east-1
        '''
    }

    stage('Build-Images') {
        sh 'docker build -t inventoryimage:v1 .'
    }

    stage('SonarQube Analysis') {
        def scannerHome = tool 'SonarScanner for .NET'

        withSonarQubeEnv(mysonar) {
            sh """
                dotnet ${scannerHome}/SonarScanner.MSBuild.dll begin \
                /k:"inventory-service"
            """

            sh 'dotnet build'

            sh """
                dotnet ${scannerHome}/SonarScanner.MSBuild.dll end
            """
        }
    }

    stage('Quality-Gates') {
        waitForQualityGate(
            abortPipeline: true,
            credentialsId: 'sonar-token'
        )
    }

    stage('Trivy') {
        sh 'trivy image inventoryimage:v1 > .inventorytxt'
    }

    stage('Tag-Push-Registry') {
        withDockerRegistry(
            credentialsId: 'Regestry',
            url: 'https://index.docker.io/v1/'
        ) {
            sh '''
                docker tag inventoryimage:v1 chakalimurali/musicrepo:inventory
                docker push chakalimurali/musicrepo:inventory
            '''
        }
    }
}
