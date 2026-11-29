#!/bin/bash -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(realpath "${SCRIPT_DIR}/../..")"
OVERLAY_DIR="${PROJECT_DIR}/overlay"
POKY_DIR="${PROJECT_DIR}/workspace/sources/poky"

echo "Project root: ${PROJECT_DIR}"

IMAGE_NAME="yocto-robotic-env:scarthgap"
DOCKERFILE_PATH="${PROJECT_DIR}/tools/docker/Dockerfile"

if ! docker image inspect "${IMAGE_NAME}" > /dev/null 2>&1; then
    echo ">>> Build Image ..."
    docker build -t "${IMAGE_NAME}" -f "${DOCKERFILE_PATH}" "${PROJECT_DIR}/tools/docker"
fi

mkdir -p "${PROJECT_DIR}/tmp" "${PROJECT_DIR}/workspace"

if [ -f "${HOME}/.gitconfig" ]; then
    cp "${HOME}/.gitconfig" "${PROJECT_DIR}/tmp/.gitconfig"
else
    touch "${PROJECT_DIR}/tmp/.gitconfig"
fi

echo ">>> Linking overlay layers into poky..."

find "${POKY_DIR}" -maxdepth 1 -xtype l -delete

if [ -d "${OVERLAY_DIR}" ]; then
    for layer in "${OVERLAY_DIR}"/meta-*; do
        if [ -d "${layer}" ]; then
            layer_name=$(basename "${layer}")
            target_link="${POKY_DIR}/${layer_name}"
            
            ln -sfn "${layer}" "${target_link}"
            echo "  [Linked] ${layer_name} -> ${target_link}"
        fi
    done
fi

docker run --rm -it \
    --memory="5.5g" \
    --memory-swap="20g" \
    --cpus="8" \
    -e GIT_CONFIG_GLOBAL=/tmp/.gitconfig \
    -e BB_NUMBER_THREADS="6" \
    -e PARALLEL_MAKE="-j 4" \
    -v ${PROJECT_DIR}/tmp/.gitconfig:/tmp/.gitconfig \
    -v ${PROJECT_DIR}:/manifest \
    -v ${PROJECT_DIR}/workspace:/workdir \
    --workdir=/workdir \
    ${IMAGE_NAME}
