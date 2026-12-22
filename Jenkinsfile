pipeline {
    agent any
    stages {
        stage('Code-Build(payment-service)') {
            steps {
                sh '''
                    bundle config set --local path 'vendor/bundle'
                    bundle install
                    ruby -c app.rb
                '''
            }
        }
    }
}
