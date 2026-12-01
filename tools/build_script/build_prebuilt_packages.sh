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

ESP_GIT_URL="https://github.com/lequochaidevh/fork-esp-fc.git"
ESP_GIT_BRANCH="master"
ESP_TARGET="esp32s3"
ESP_IDF_IMAGE="espressif/idf:v5.2.2"

# recipe (esp32s-fc-fw_1.0.0.bb -> PN = esp32s-fc-fw)
PKG_NAME="esp32s-fc-fw"
OUTPUT_BIN_NAME="esp"

# prebuilt path in Host and Docker
HOST_PREBUILT_BASE="${PROJECT_DIR}/workspace/prebuilt"
DOCKER_PREBUILT_BASE="/workdir/prebuilt"

ESP_BUILD_WORK="${PROJECT_DIR}/workspace/external/esp-fw"
PIO_CACHE_DIR="${PROJECT_DIR}/workspace/pio-cache"
TARGET_OUTPUT_DIR="${HOST_PREBUILT_BASE}/${PKG_NAME}"

build_esp32_prebuilt() {
    echo ">>> [1/2] Fetching & Building PlatformIO Firmware (${PIO_ENV})..."
    mkdir -p "${ESP_BUILD_WORK}" "${PIO_CACHE_DIR}" "${TARGET_OUTPUT_DIR}"

    if [ ! -d "${ESP_BUILD_WORK}/.git" ]; then
        git clone -b "${ESP_GIT_BRANCH}" --recursive "${ESP_GIT_URL}" "${ESP_BUILD_WORK}"
    else
        git -C "${ESP_BUILD_WORK}" fetch origin
        git -C "${ESP_BUILD_WORK}" reset --hard "origin/${ESP_GIT_BRANCH}"
        git -C "${ESP_BUILD_WORK}" submodule update --init --recursive
    fi

    PIO_ENV="esp32s3"

    # WARNING: Running pip as the 'root' user can result in broken permissions and conflicting behaviour with the system package manager. It is recommended to use a virtual environment instead: https://pip.pypa.io/warnings/venv

    docker run --rm \
        --memory="3g" \
        --cpus="4" \
        -e PLATFORMIO_CORE_DIR="/pio-cache" \
        -v "${ESP_BUILD_WORK}:/project" \
        -v "${PIO_CACHE_DIR}:/pio-cache" \
        -w /project \
        python:3.11-slim \
        bash -c "pip install -q platformio && pio run -e ${PIO_ENV:-esp32s3}"


    PIO_BUILD_OUT="${ESP_BUILD_WORK}/.pio/build/${PIO_ENV}"
    BUILT_BIN=$(find "${PIO_BUILD_OUT}" -maxdepth 1 -name "*merged*.bin" -o -name "firmware.bin" | sort | head -n 1)

    if [ -f "${BUILT_BIN}" ]; then
        cp -f "${BUILT_BIN}" "${TARGET_OUTPUT_DIR}/${OUTPUT_BIN_NAME}"
        echo ">>> Prebuilt successfully: ${TARGET_OUTPUT_DIR}/${OUTPUT_BIN_NAME} (from $(basename "${BUILT_BIN}"))"
    else
        echo "!!! Error: Can not found file .bin after build!"
        exit 1
    fi
}

build_esp32_prebuilt
