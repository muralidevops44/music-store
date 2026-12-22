pipeline {
    agent any

    stages {
        stage('Deploy') {
            steps {
                withDockerRegistry(credentialsId: 'Regestry', url: 'https://index.docker.io/v1/') {
                    sh '''
                    docker swarm init || true
                    docker stack deploy murali --compose-file=compose.yml
                    '''
                }
            }
        }

        stage('Verify') {
            steps {
                sh '''
                docker stack ls
                '''
            }
        }
    }
}
