#!/usr/bin/env bash
# Setup remote server for deployment
# Usage: bash setup-remote-server.sh
# Run this on the staging/production server

set -e

echo "Installing Docker and dependencies..."

# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker "$USER"
rm get-docker.sh

# Install Docker Compose plugin
sudo curl -SL https://github.com/docker/compose/releases/download/v2.28.1/docker-compose-linux-x86_64 -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Install Git
sudo apt-get update
sudo apt-get install -y git curl

echo "Docker and Git installed successfully!"
echo ""

# Create app directory
APP_DIR="${1:-/home/$USER/sar-app}"
mkdir -p "$APP_DIR"
cd "$APP_DIR"

echo "Repository directory: $APP_DIR"
echo ""

read -p "Enter your GitHub repository clone URL (e.g., https://github.com/org/sar-app.git): " REPO_URL

git clone "$REPO_URL" .

echo "Repository cloned successfully!"
echo ""

# Create .env from template
if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env from template. Please edit it with your actual secrets:"
  echo ""
  echo "  nano $APP_DIR/.env"
  echo ""
  echo "Important secrets to configure:"
  echo "  - JWT_SECRET_KEY: Use a strong random key (openssl rand -hex 32)"
  echo "  - POSTGRES_PASSWORD: Strong database password"
  echo "  - GRAFANA_ADMIN_PASSWORD: Grafana UI password"
else
  echo ".env already exists"
fi

echo ""
echo "Testing Docker and Docker Compose..."
docker --version
docker compose version

echo ""
echo "Server setup complete!"
echo ""
echo "Next steps:"
echo "1. Edit .env with your secrets"
echo "2. Run: docker compose up -d"
echo "3. Verify: curl http://localhost:8000/health"
