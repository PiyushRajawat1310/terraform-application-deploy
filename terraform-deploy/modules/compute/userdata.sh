#!/bin/bash
set -e

yum update -y
amazon-linux-extras install docker -y
systemctl enable docker
systemctl start docker

sleep 15

# Remove old containers if any
docker rm -f strapi nginx || true

# Run Strapi (localhost only)
docker run -d \
  --name strapi \
  -e HOST=127.0.0.1 \
  -e PORT=1337 \
  -p 127.0.0.1:1337:1337 \
  strapi/strapi

# Run nginx proxy (NO docker DNS)
docker run -d \
  --name nginx \
  -p 80:80 \
  nginx:alpine \
  sh -c "echo '
server {
  listen 80;
  location / {
    proxy_pass http://127.0.0.1:1337;
    proxy_set_header Host \$host;
    proxy_set_header X-Real-IP \$remote_addr;
  }
}
' > /etc/nginx/conf.d/default.conf && nginx -g 'daemon off;'"


