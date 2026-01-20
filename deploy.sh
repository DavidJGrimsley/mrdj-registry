#!/bin/bash
# Deployment script for mrdj-registry to VPS

set -e

VPS_USER="deployer"
VPS_HOST="DavidJGrimsley.com"
DEPLOY_PATH="/home/deployer/mrdj-registry"
APP_NAME="mrdj-registry"
PORT=4010

echo "=== Deploying mrdj-registry to VPS ==="

# Build locally (no build step; just install deps for lockfile updates)
echo "Installing dependencies..."
npm install

# Create deployment package
echo "Creating deployment package..."
tar -czf deploy.tar.gz src/ registry.json package.json package-lock.json README.md

# Copy to VPS
echo "Copying files to VPS..."
scp deploy.tar.gz ${VPS_USER}@${VPS_HOST}:/tmp/

# Deploy on VPS
echo "Deploying on VPS..."
ssh ${VPS_USER}@${VPS_HOST} << EOF
  set -e
  
  # Create directory if it doesn't exist
  mkdir -p ${DEPLOY_PATH}
  cd ${DEPLOY_PATH}
  
  # Extract files
  tar -xzf /tmp/deploy.tar.gz
  rm /tmp/deploy.tar.gz
  
  # Install dependencies (production only)
  npm ci --production
  
  # Restart with PM2
  if pm2 describe ${APP_NAME} > /dev/null 2>&1; then
    echo "Restarting existing PM2 process..."
    pm2 restart ${APP_NAME}
  else
    echo "Starting new PM2 process..."
    pm2 start src/index.js --name ${APP_NAME} -- --port ${PORT}
    pm2 save
  fi
  
  # Show status
  pm2 info ${APP_NAME}
EOF

# Cleanup
rm deploy.tar.gz

echo "=== Deployment complete ==="
echo "Health check: http://127.0.0.1:${PORT}/health"
