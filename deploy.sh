#!/bin/bash

# Variables
EC2_IP="13.233.2.92"
KEY="$HOME/.ssh/prod.pem"   # full path to your key
APP_DIR="./app"                 # folder where your Dockerfile & app are

# Build Docker image locally
docker build -t demo-app:latest $APP_DIR

# Save image to tar
docker save demo-app:latest -o demo-app.tar

# Copy to EC2
scp -i $KEY demo-app.tar ubuntu@$EC2_IP:~/

# SSH into EC2 and load/run container
ssh -i $KEY ubuntu@$EC2_IP << EOF
  docker load -i demo-app.tar
  docker stop demo-app || true
  docker rm demo-app || true
  docker run -d --name demo-app -p 80:3000 demo-app:latest
EOF

echo "✅ Deployment Complete! Visit: http://$EC2_IP"
