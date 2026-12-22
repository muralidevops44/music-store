
pipeline {
    agent any

    stages {
        stage('Code-Build') {
            steps {
                sh '''
                    mvn -B clean package -DskipTests
                    rm -rf java-store
                    mkdir -p java-store
                    cp target/*.jar java-store/
                '''
            }
        }

        stage('SonarQube Analysis') {
            steps {
                script {
                    def mvn = tool 'mymaven'

                    withSonarQubeEnv('mysonar') {
                        sh """
                            ${mvn}/bin/mvn clean verify \
                                org.sonarsource.scanner.maven:sonar-maven-plugin:sonar \
                                -Dsonar.projectKey=catalog-service \
                                -Dsonar.projectName='catalog-service'
                        """
                    }
                }
            }
        }

        stage('Quality-Gates') {
            steps {
                waitForQualityGate abortPipeline: true, credentialsId: 'sonar-token'
            }
        }

        stage('Upload to S3') {
            steps {
                sh '''
                    aws s3 cp java-store/ \
                        s3://chakalidevops-pushpa-app-bucket/build-${BUILD_NUMBER}/catalog-service/ \
                        --recursive --region us-east-1
                '''
            }
        }

        stage('Build-Images') {
            steps {
                sh 'docker build -t catalogimage:v1 .'
            }
        }

        stage('Trivy') {
            steps {
                sh 'trivy image catalogimage:v1 > .catalogtxt'
            }
        }

        stage('Tag-Push-Registry') {
            steps {
                withDockerRegistry(
                    credentialsId: 'Regestry',
                    url: 'https://index.docker.io/v1/'
                ) {
                    sh '''
                        docker tag catalogimage:v1 chakalimurali/musicrepo:catalog
                        docker push chakalimurali/musicrepo:catalog
                    '''
                }
            }
        }
    }
}
