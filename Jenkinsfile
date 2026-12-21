node {
  stage('SCM') {
    checkout scm
  }
  def scannerHome = tool 'SonarScanner'
  def mvn = tool 'mymaven'
  stage('Frontend-(Nodejs)') {
    withSonarQubeEnv() {
      sh "${scannerHome}/bin/sonar-scanner -Dsonar.projectKey=frontend-nodejs -Dsonar.sources=services/frontend"
    }
    waitForQualityGate abortPipeline: true, credentialsId: 'sonar-token'
  }
  stage('Api-Gateway-(Node.js)') {
    withSonarQubeEnv() {
      sh "${scannerHome}/bin/sonar-scanner -Dsonar.projectKey=api-gateway-nodejs -Dsonar.sources=services/api-gateway"
    }
    waitForQualityGate abortPipeline: true, credentialsId: 'sonar-token'
  }
  stage('catalog-service (Java)') {
    dir('services/catalog-service') {
      withSonarQubeEnv() {
        sh "${mvn}/bin/mvn clean verify -DskipTests org.sonarsource.scanner.maven:sonar-maven-plugin:sonar -Dsonar.projectKey=Catalog-Service--java- -Dsonar.projectName=catalog-service-java"
      }
    }
    waitForQualityGate abortPipeline: true, credentialsId: 'sonar-token'
  }
  stage('Shop-Inventory-Service-.NET') {
    dir('services/inventory-service') {
      withSonarQubeEnv() {
        sh 'dotnet tool update dotnet-sonarscanner --tool-path $WORKSPACE/.sonar-tools'
        sh '$WORKSPACE/.sonar-tools/dotnet-sonarscanner begin /k:"Shop-Inventory-Service-.NET-" /d:sonar.host.url=$SONAR_HOST_URL /d:sonar.token=$SONAR_AUTH_TOKEN'
        sh 'dotnet build'
        sh '$WORKSPACE/.sonar-tools/dotnet-sonarscanner end /d:sonar.token=$SONAR_AUTH_TOKEN'
      }
    }
    waitForQualityGate abortPipeline: true, credentialsId: 'sonar-token'
  }
  stage('Cart-Service-Nodejs(PostGres)') {
    withSonarQubeEnv() {
      sh "${scannerHome}/bin/sonar-scanner -Dsonar.projectKey=Cart-Service-Nodejs-PostGres- -Dsonar.sources=services/cart-service"
    }
    waitForQualityGate abortPipeline: true, credentialsId: 'sonar-token'
  }
  stage('order-service(Python)') {
    withSonarQubeEnv() {
      sh "${scannerHome}/bin/sonar-scanner -Dsonar.projectKey=order-service-Python -Dsonar.sources=services/order-service"
    }
    waitForQualityGate abortPipeline: true, credentialsId: 'sonar-token'
  }
  stage('Payment-service(Ruby)') {
    withSonarQubeEnv() {
      sh "${scannerHome}/bin/sonar-scanner -Dsonar.projectKey=Payment-service-Ruby- -Dsonar.sources=services/payment-service"
    }
    waitForQualityGate abortPipeline: true, credentialsId: 'sonar-token'
  }
  stage('shipping-service(Python)') {
    withSonarQubeEnv() {
      sh "${scannerHome}/bin/sonar-scanner -Dsonar.projectKey=shipping-service -Dsonar.sources=services/shipping-service"
    }
    waitForQualityGate abortPipeline: true, credentialsId: 'sonar-token'
  }
  
    
}
