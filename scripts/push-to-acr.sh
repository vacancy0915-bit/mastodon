#!/usr/bin/env bash
# Build linux/amd64 images on this Mac and push to Aliyun personal ACR.
# Usage:
#   ./scripts/push-to-acr.sh
#
# Uses a China-reachable mirror for ruby/node base images by default.
# Override if needed:
#   BASE_REGISTRY=docker.1ms.run/library ./scripts/push-to-acr.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

REGISTRY="${ALIYUN_REGISTRY:-crpi-g0u2ylamkusqmw66.cn-hangzhou.personal.cr.aliyuncs.com}"
NAMESPACE="${ALIYUN_NAMESPACE:-wcqqqqq}"
REPO="${ALIYUN_REPO:-qqq}"
TAG="${IMAGE_TAG:-latest}"
USERNAME="${ALIYUN_USERNAME:-nick5079718883}"
# DaoCloud Hub mirror — avoids registry-1.docker.io timeouts in CN
BASE_REGISTRY="${BASE_REGISTRY:-docker.m.daocloud.io/library}"

WEB_IMAGE="${REGISTRY}/${NAMESPACE}/${REPO}:${TAG}"
STREAMING_IMAGE="${REGISTRY}/${NAMESPACE}/${REPO}:streaming"

# Avoid leaking host Clash proxy (127.0.0.1:7892) into the build container
unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY ALL_PROXY all_proxy || true

echo "==> Prefetch media sources (libvips / ffmpeg)"
chmod +x scripts/fetch-media-deps.sh
./scripts/fetch-media-deps.sh

echo "==> Login to ACR as ${USERNAME}"
docker login --username="${USERNAME}" "${REGISTRY}"

echo "==> Pull base images via ${BASE_REGISTRY} (smoke test)"
docker pull --platform linux/amd64 "${BASE_REGISTRY}/node:24-trixie-slim"
docker pull --platform linux/amd64 "${BASE_REGISTRY}/ruby:4.0.6-slim-trixie"

echo "==> Build web/sidekiq image for linux/amd64"
docker buildx build \
  --platform linux/amd64 \
  --build-arg "BASE_REGISTRY=${BASE_REGISTRY}" \
  -t "${WEB_IMAGE}" \
  -t "mastodon-custom:${TAG}" \
  --load \
  .

echo "==> Push ${WEB_IMAGE}"
docker push "${WEB_IMAGE}"

if [[ "${SKIP_STREAMING:-0}" != "1" ]]; then
  echo "==> Build streaming image for linux/amd64"
  docker buildx build \
    --platform linux/amd64 \
    --build-arg "BASE_REGISTRY=${BASE_REGISTRY}" \
    -f streaming/Dockerfile \
    -t "${STREAMING_IMAGE}" \
    -t "mastodon-streaming-custom:latest" \
    --load \
    .

  echo "==> Push ${STREAMING_IMAGE}"
  docker push "${STREAMING_IMAGE}"
fi

echo
echo "Done."
echo "  Web:       ${WEB_IMAGE}"
echo "  Streaming: ${STREAMING_IMAGE}"
echo
echo "On server:"
echo "  cp .env.images.example .env.images"
echo "  ./scripts/server-pull-acr.sh"
echo "  docker compose --env-file .env.images -f docker-compose.yml -f docker-compose.acr.yml up -d --no-build"
