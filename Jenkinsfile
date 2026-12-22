pipeline {
    agent any
    stages {
        stage('Code-Build(payment-service)') {
            steps {
                sh '''
                    bundle install
                    ruby -c app.rb
                    bundle config set --local path 'vendor/bundle'
                    bundle install
                    cp Gemfile Gemfile.lock ../../ruby-store/
                '''
            }
        }
    }
}
