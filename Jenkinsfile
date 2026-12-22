node {
    stage('SCM') {
        checkout scm
    }

    stage('Deploy') {
        withDockerRegistry(credentialsId: 'Regestry') {
            sh 'docker stack deploy --compose-file=compose.yml murali'
        }
    }

    stage('Verify') {
        sh '''
        docker stack ls
        '''
        
    }
}  
