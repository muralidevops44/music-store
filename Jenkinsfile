pipeline {
    agent any
    stages {
        stage('Code-Build(catalog-service)') {
            steps {
                sh '''
                    mvn -B clean package -DskipTests
                '''
            }
        }
    }
}
