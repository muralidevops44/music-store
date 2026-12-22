pipeline {
    agent any
    stages {
        stage('Code-Build(shipping-service)') {
            steps {
                sh '''
                    python3 -m venv venv
                    . venv/bin/activate
                    pip install -r requirements.txt
                    python -m py_compile main.py
                '''
            }
        }
    }
}
