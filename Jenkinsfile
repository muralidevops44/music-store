pipeline {
    agent any
    stages {
        stage('Code-Build(load-generator)') {
            steps {
                sh '''
                    rm -rf node-store
                    mkdir -p node-store/load-generator
                    npm install
                    npm run build --if-present
                    cp package.json node-store/load-generator/
                '''
            }
        }
    }
}
