#!/bin/bash
# Install Nexus 3 in Docker (Amazon Linux 2023)
set -e

# 1. Docker must be installed (setup.sh already does this)
if ! command -v docker >/dev/null 2>&1; then
  sudo dnf install -y docker
  sudo systemctl enable --now docker
fi


# 2. Data volume (keeps your repositories and users)
sudo docker volume create nexus-data

# 3. Run Nexus
sudo docker rm -f nexus 2>/dev/null || true
sudo docker run -d --name nexus --restart unless-stopped \
  -p 8081:8081 \
  -v nexus-data:/nexus-data \
  sonatype/nexus3

# 4. Wait until Nexus answers (first start takes 2-3 minutes)
echo "Waiting for Nexus to start..."
for i in $(seq 1 60); do
  if curl -s -o /dev/null -w "%{http_code}" http://localhost:8081 | grep -q 200; then
    echo "Nexus is up."
    break
  fi
  sleep 10
done

# 5. Show the first admin password
echo "------ NEXUS ------"
echo "User: admin"
echo -n "Password: "
sudo docker exec nexus cat /nexus-data/admin.password || echo "(not found: it was already changed)"
echo
echo "Open from your PC with the tunnel, then http://localhost:8081"
