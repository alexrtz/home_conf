#!/bin/bash
#
# Build a container image with the 'dev' micromamba environment, set up by
# setup.sh for the user mm_user.
#
# Usage: ./build_image.sh [env_file] [image_tag] [extra build args...]
#   env_file   defaults to environment_headless.yml next to this script
#   image_tag  defaults to mm_dev:latest
#
# Environment:
#   CONTAINER_ENGINE  podman or docker (default: podman if present, else docker)
#   CUDA_VERSION      CUDA version to declare at build time (default: taken
#                     from the env file's cuda-version pin, none if absent)

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

ENV_FILE="${1:-$SCRIPT_DIR/environment_headless.yml}"
IMAGE_TAG="${2:-mm_dev:latest}"
shift 2 2>/dev/null || shift $#

if [ ! -f "$ENV_FILE" ]; then
    echo "Error: environment file '$ENV_FILE' not found" >&2
    exit 1
fi

if [ -z "$CONTAINER_ENGINE" ]; then
    if command -v podman > /dev/null 2>&1; then
        CONTAINER_ENGINE=podman
    elif command -v docker > /dev/null 2>&1; then
        CONTAINER_ENGINE=docker
    else
        echo "Error: neither podman nor docker found" >&2
        exit 1
    fi
fi

# CUDA builds need the __cuda virtual package, which cannot be detected
# without a GPU: declare the version the environment pins.
if [ -z "${CUDA_VERSION+x}" ]; then
    CUDA_VERSION="$(sed -n 's/^ *- *cuda-version=\([0-9.]*\).*/\1/p' "$ENV_FILE" | head -1)"
fi

# Stage the build context: the env file is copied in as environment.yml
BUILD_DIR="$(mktemp -d)"
trap 'rm -rf "$BUILD_DIR"' EXIT
cp "$SCRIPT_DIR/Containerfile" "$SCRIPT_DIR/setup.sh" "$BUILD_DIR/"
cp "$ENV_FILE" "$BUILD_DIR/environment.yml"

echo "Building image '$IMAGE_TAG' from '$ENV_FILE' with $CONTAINER_ENGINE" \
     "(CUDA: ${CUDA_VERSION:-none})..."

"$CONTAINER_ENGINE" build \
    --platform linux/amd64 \
    -f "$BUILD_DIR/Containerfile" \
    -t "$IMAGE_TAG" \
    --build-arg "CUDA_VERSION=$CUDA_VERSION" \
    "$@" \
    "$BUILD_DIR"

echo ""
echo "Image '$IMAGE_TAG' built. To start a shell in it, run:"
echo "  $CONTAINER_ENGINE run --rm -it $IMAGE_TAG"
