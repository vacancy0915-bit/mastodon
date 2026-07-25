#!/usr/bin/env bash
# Prefetch libvips / ffmpeg sources so Docker build does not hit GitHub.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${ROOT}/docker-deps"
mkdir -p "${DEST}"

VIPS_VERSION="${VIPS_VERSION:-8.18.4}"
FFMPEG_VERSION="${FFMPEG_VERSION:-8.1.2}"

VIPS_FILE="vips-${VIPS_VERSION}.tar.xz"
FFMPEG_FILE="ffmpeg-n${FFMPEG_VERSION}.tar.gz"

VIPS_PATH="libvips/libvips/releases/download/v${VIPS_VERSION}/${VIPS_FILE}"
FFMPEG_PATH="FFmpeg/FFmpeg/archive/refs/tags/n${FFMPEG_VERSION}.tar.gz"

PROXIES=(
  "https://ghfast.top/https://github.com/"
  "https://gh-proxy.com/https://github.com/"
  "https://mirror.ghproxy.com/https://github.com/"
  "https://github.com/"
)

download() {
  local rel="$1"
  local out="$2"
  local url

  if [[ -f "${out}" ]]; then
    echo "OK (exists): ${out}"
    return 0
  fi

  for prefix in "${PROXIES[@]}"; do
    url="${prefix}${rel}"
    echo "Trying: ${url}"
    if curl -fL --retry 3 --retry-delay 2 --connect-timeout 20 -o "${out}.partial" "${url}"; then
      mv "${out}.partial" "${out}"
      echo "Saved: ${out}"
      return 0
    fi
    rm -f "${out}.partial"
  done

  echo "FAILED to download ${rel}" >&2
  return 1
}

download "${VIPS_PATH}" "${DEST}/${VIPS_FILE}"
download "${FFMPEG_PATH}" "${DEST}/${FFMPEG_FILE}"

echo
echo "Done. Next:"
echo "  DOCKER_BUILDKIT=1 docker compose build"
echo "  docker compose up -d"
