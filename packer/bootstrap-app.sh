#!/usr/bin/env bash
set -euo pipefail

if [ ! -f /etc/myapp.env ]; then
  echo "No env file found, skipping app start"
  exit 0
fi

source /etc/myapp.env

docker pull "${REGISTRY_IMAGE}:${IMAGE_TAG}"

docker rm -f myapp >/dev/null 2>&1 || true

docker run -d \
  --name myapp \
  --restart always \
  -p "${APP_PORT}:${APP_PORT}" \
  --env-file /etc/myapp.env \
  "${REGISTRY_IMAGE}:${IMAGE_TAG}"