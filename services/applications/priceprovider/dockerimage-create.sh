#!/bin/bash
set -euo pipefail

# Always execute from this script directory so relative paths are stable
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_ROOT="$(cd "${SCRIPT_DIR}/../../../.." && pwd)"
DOCKERFILE="${SCRIPT_DIR}/Dockerfile"

# Use provided version or default to 0.0.0-SNAPSHOT
VERSION=${1:-0.0.0-SNAPSHOT}
IMAGE_NAME="price-provider-service"

if [ ! -d "${WORKSPACE_ROOT}/commercecommons/services/platform" ]; then
    echo "ERROR: Sibling commercecommons checkout not found at ${WORKSPACE_ROOT}/commercecommons/services/platform" >&2
    echo "Check out commerce-stack-solutions/commercecommons next to priceprovider before building." >&2
    exit 1
fi

echo "Building Docker image ${IMAGE_NAME}:${VERSION}..."

# Build the Docker image using the parent workspace directory as context so that
# COPY commercecommons/services/platform/... and COPY priceprovider/... resolve.
docker build -t "${IMAGE_NAME}:${VERSION}" -f "${DOCKERFILE}" "${WORKSPACE_ROOT}"

echo "Docker image ${IMAGE_NAME}:${VERSION} built successfully."