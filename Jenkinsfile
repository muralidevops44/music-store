pipeline {
    agent any
    stages {
        stage('Code-Build(cart-service)') {
            steps {
                sh '''
                    rm -rf node-store
                    mkdir -p node-store/cart-service
                    npm install
                    npm run build --if-present
                    cp package.json node-store/cart-service/
                '''
            }
        }
    }
}
