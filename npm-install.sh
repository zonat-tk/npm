#!/bin/bash
set -e

echo "============================================="
echo " Installing Nginx Proxy Manager (NPM) "
echo " On Debian 12 LXC (Proxmox Container) "
echo " Script by Talha Ali "
echo " (www.zonatsolutions.com) "
echo "============================================="

# Update system
echo ">>> Updating system..."
apt update -y && apt upgrade -y

# Install required packages
echo ">>> Installing dependencies..."
apt install -y curl sudo gnupg2 ca-certificates lsb-release software-properties-common

# Install Docker
echo ">>> Installing Docker..."
curl -fsSL https://get.docker.com | sh

# Enable Docker
systemctl enable docker
systemctl start docker

# Create directory for NPM
echo ">>> Creating directory /opt/npm ..."
mkdir -p /opt/npm
cd /opt/npm

# Create Docker Compose file
echo ">>> Creating docker-compose.yml..."
cat > docker-compose.yml << 'EOF'
version: '3'
services:
  app:
    image: 'jc21/nginx-proxy-manager:latest'
    restart: unless-stopped
    ports:
      - '80:80'
      - '81:81'
      - '443:443'
    volumes:
      - ./data:/data
      - ./letsencrypt:/etc/letsencrypt
EOF

# Install Docker Compose plugin
echo ">>> Installing docker compose plugin..."
mkdir -p /usr/local/lib/docker/cli-plugins
curl -SL https://github.com/docker/compose/releases/download/v2.29.1/docker-compose-linux-x86_64 \
     -o /usr/local/lib/docker/cli-plugins/docker-compose
chmod +x /usr/local/lib/docker/cli-plugins/docker-compose

# Start Nginx Proxy Manager
echo ">>> Starting NPM using Docker compose..."
docker compose up -d

echo "============================================="
echo " NGINX PROXY MANAGER INSTALLED! "
echo "============================================="
echo "Access it via:"
echo
IP=$(ip -4 -o addr show | grep -v '127.0.0.1' | awk '{print $4}' | cut -d/ -f1 | head -n 1)
echo "➡️  Access NPM Admin:  http://${IP}:81"
echo
echo -e "\e[1;37;42m Script by Talha Ali (Zonat Solutions) \e[0m "
echo -e "\e[1;30;47m Support My Efforts by Subscribing my YouTube \e[0m"
echo -e "\e[1;30;47m Channel and like the Videos :) Thank you \e[0m"
echo -e "\e[1;31;47m or buy me coffee: donate.zonatsolutions.com \e[0m"
