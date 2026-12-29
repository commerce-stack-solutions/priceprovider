#!/bin/bash
set -euo pipefail

# Always execute from this script directory so relative paths are stable
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOCKERFILE="${SCRIPT_DIR}/Dockerfile.db-migrate"

# Use provided version or default to 0.0.0-SNAPSHOT
VERSION=${1:-0.0.0-SNAPSHOT}
IMAGE_NAME="price-provider-db-migrate"

echo "Building Docker image ${IMAGE_NAME}:${VERSION}..."

docker build -t "${IMAGE_NAME}:${VERSION}" -f "${DOCKERFILE}" "${SCRIPT_DIR}"

echo "Docker image ${IMAGE_NAME}:${VERSION} built successfully."
