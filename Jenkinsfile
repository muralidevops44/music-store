pipeline {
    agent any

    stages {
        stage('Code-Build(frontend)'){
            steps{
                sh '''
                rm -rf node-store
                mkdir node-store
                cd services/frontend
                npm install
                npm run build --if-present
                mkdir -p ../../node-store/frontend
                cp package.json ../../node-store/frontend/
                cd ../..
            }

        }
    }
}