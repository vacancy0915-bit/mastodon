#!/usr/bin/env bash
# Pull Mastodon images from Aliyun ACR on the China server.
# Usage:
#   cp .env.images.example .env.images   # edit values
#   ./scripts/server-pull-acr.sh
#   docker compose --env-file .env.images -f docker-compose.yml -f docker-compose.acr.yml up -d --no-build
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if [[ -f .env.images ]]; then
  # shellcheck disable=SC1091
  set -a
  source .env.images
  set +a
fi

: "${ALIYUN_REGISTRY:?Set ALIYUN_REGISTRY in .env.images}"
: "${ALIYUN_IMAGE_WEB:?Set ALIYUN_IMAGE_WEB in .env.images}"
: "${ALIYUN_IMAGE_STREAMING:?Set ALIYUN_IMAGE_STREAMING in .env.images}"

if [[ -z "${ALIYUN_USERNAME:-}" || -z "${ALIYUN_PASSWORD:-}" ]]; then
  echo "Login to ACR (or export ALIYUN_USERNAME / ALIYUN_PASSWORD first):"
  docker login "$ALIYUN_REGISTRY"
else
  echo "$ALIYUN_PASSWORD" | docker login "$ALIYUN_REGISTRY" -u "$ALIYUN_USERNAME" --password-stdin
fi

echo "Pulling ${ALIYUN_IMAGE_WEB}"
docker pull "$ALIYUN_IMAGE_WEB"

echo "Pulling ${ALIYUN_IMAGE_STREAMING}"
docker pull "$ALIYUN_IMAGE_STREAMING"

echo
echo "Done. Start with:"
echo "  docker compose --env-file .env.images -f docker-compose.yml -f docker-compose.acr.yml up -d --no-build"
