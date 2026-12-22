pipeline {
    agent any
    stages {
        stage('Code-Build(payment-service)') {
            steps {
                sh '''
                    bundle install
                    ruby -c app.rb
                '''
            }
        }
    }
}
