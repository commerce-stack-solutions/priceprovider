#!/bin/bash
set -euo pipefail

# Use provided version or default to 0.0.0-SNAPSHOT
VERSION=${1:-0.0.0-SNAPSHOT}
IMAGE_NAME="price-manager-app"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_ROOT="$(cd "${SCRIPT_DIR}/../../.." && pwd)"
APP_DOCKERFILE="${SCRIPT_DIR}/Dockerfile"

if [ ! -d "${WORKSPACE_ROOT}/commercecommons/apps-libs" ]; then
    echo "ERROR: Sibling commercecommons checkout not found at ${WORKSPACE_ROOT}/commercecommons/apps-libs" >&2
    echo "Check out commerce-stack-solutions/commercecommons next to priceprovider before building." >&2
    exit 1
fi

echo "Building Docker image ${IMAGE_NAME}:${VERSION}..."

# Build the Docker image using the parent workspace directory as context so that
# COPY commercecommons/apps-libs/... and COPY priceprovider/apps/priceprovider/... resolve.
docker build -f "${APP_DOCKERFILE}" -t "${IMAGE_NAME}:${VERSION}" "${WORKSPACE_ROOT}"

echo "Docker image ${IMAGE_NAME}:${VERSION} built successfully."
