pipeline {
    agent any
    stages {
        stage('Code-Build(inventory-service)') {
            steps {
                sh '''
                    dotnet restore
                    dotnet build -c Release --no-restore
                    dotnet publish -c Release -o out
                '''
            }
        }
    }
}
