pipeline {
    agent any

    stages {
        stage('Code-Build(frontend)') {
            steps {
                sh '''
                    rm -rf node-store
                    mkdir -p node-store/frontend
                    npm install
                    npm run build --if-present
                    cp package.json node-store/frontend/
                '''
            }
        }
    }
}
