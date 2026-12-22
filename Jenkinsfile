node {
    stage('SCM') {
        checkout scm
    }

    stage('Deploy') {
        withDockerRegistry(credentialsId: 'Regestry') {
            sh '''
                docker stack deploy murali--compose-file=compose.yml
            '''
        }
    }

    stage('Verify') {
        sh '''
        docker stack ls
        '''
        
    }
}  
