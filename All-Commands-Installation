#!/bin/bash
# Setup script for the Music Store DevOps project (Amazon Linux 2023)
# Run as ec2-user:  ./setup.sh
set -e

# 1. Update the server and install basic tools
sudo dnf update -y
sudo dnf install -y git wget unzip tar

# 2. Java 21 (needed to build catalog-service and to run Jenkins)
sudo dnf install -y java-21-amazon-corretto-devel

# 3. Maven (builds the Java service)
cd /tmp
wget https://archive.apache.org/dist/maven/maven-3/3.9.9/binaries/apache-maven-3.9.9-bin.tar.gz
sudo tar -xzf apache-maven-3.9.9-bin.tar.gz -C /opt
sudo ln -sf /opt/apache-maven-3.9.9/bin/mvn /usr/local/bin/mvn

# 4. Node.js, Python, Ruby and .NET (build the other services)
sudo dnf install -y nodejs npm
sudo dnf install -y python3 python3-pip
sudo dnf install -y ruby ruby-devel rubygem-bundler gcc make
sudo dnf install -y dotnet-sdk-8.0

# 5. Docker (builds and pushes images)
sudo dnf install -y docker
sudo systemctl enable --now docker
sudo usermod -aG docker ec2-user

# 6. Docker Compose plugin (docker compose up / down)
sudo mkdir -p /usr/local/lib/docker/cli-plugins
sudo curl -SL https://github.com/docker/compose/releases/latest/download/docker-compose-linux-x86_64 \
  -o /usr/local/lib/docker/cli-plugins/docker-compose
sudo chmod +x /usr/local/lib/docker/cli-plugins/docker-compose

# 7. AWS CLI (uploads files to S3)
curl -s "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o /tmp/awscliv2.zip
unzip -q -o /tmp/awscliv2.zip -d /tmp
sudo /tmp/aws/install --update

# 8. Trivy (scans images for vulnerabilities)
cat <<'EOF' | sudo tee /etc/yum.repos.d/trivy.repo
[trivy]
name=Trivy repository
baseurl=https://aquasecurity.github.io/trivy-repo/rpm/releases/$basearch/
gpgcheck=1
enabled=1
gpgkey=https://aquasecurity.github.io/trivy-repo/rpm/public.key
EOF
sudo dnf install -y trivy

# 9. Jenkins (runs the pipeline)
sudo wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/rpm-stable/jenkins.repo
sudo rpm --import https://pkg.jenkins.io/rpm-stable/jenkins.io-2023.key
sudo dnf install -y jenkins
sudo usermod -aG docker jenkins
sudo systemctl enable --now jenkins

# 10. SonarQube (code quality) with persistent data and webhook to Jenkins allowed
sudo sysctl -w vm.max_map_count=524288
echo "vm.max_map_count=524288" | sudo tee -a /etc/sysctl.conf

PRIVATE_IP=$(hostname -I | awk '{print $1}')

sudo docker rm -f sonarqube 2>/dev/null || true
sudo docker run -d --name sonarqube --restart unless-stopped -p 9000:9000 \
  -e SONAR_VALIDATEWEBHOOKS_ALLOWEDADDRESSES=$PRIVATE_IP \
  -v sonarqube_data:/opt/sonarqube/data \
  -v sonarqube_logs:/opt/sonarqube/logs \
  -v sonarqube_extensions:/opt/sonarqube/extensions \
  sonarqube:community
# If the webhook still says "Invalid URL", replace the -e line above with:
#   -e SONAR_VALIDATEWEBHOOKS=false \

# 11. Restart Jenkins so it can use everything above
sudo systemctl restart jenkins

# 12. Check that everything is installed
echo "------ CHECK ------"
java -version
mvn -version
node -v
python3 --version
ruby -v
dotnet --version
docker --version
sudo docker compose version
aws --version
trivy --version

# 13. Show the URLs and the Jenkins first-time password
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 60" || true)
PUBLIC_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/public-ipv4 || true)
echo "------ URLS ------"
echo "Jenkins   : http://$PUBLIC_IP:8080"
echo "SonarQube : http://$PUBLIC_IP:9000  (login admin / admin, wait 1-2 minutes)"
echo "Webhook URL for SonarQube: http://$PRIVATE_IP:8080/sonarqube-webhook/"
echo "Jenkins password:"
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
