pipeline {
    agent any
    stages {
        stage('Code-Build(api-gateway)') {
            steps {
                sh '''
                    rm -rf node-store
                    mkdir -p node-store/api-gateway
                    npm install
                    npm run build --if-present
                    cp package.json node-store/api-gateway/
                '''
            }
        }
    }
}
