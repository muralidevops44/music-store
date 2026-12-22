pipeline {
    agent any

    stage('Deploy') {
        withDockerRegistry(credentialsId: 'Regestry') {
            sh '''
            docker swarm init
            docker stack deploy murali --compose-file=compose.yml
            '''
        }
    }

    stage('Verify') {
        sh '''
        docker stack ls
        '''
        
    }
}  
