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
TARGET_OUTPUT_DIR="${HOST_PREBUILT_BASE}/${PKG_NAME}"

build_esp32_prebuilt() {
    echo ">>> [1/2] Building Prebuilt for package: ${PKG_NAME}..."
    mkdir -p "${ESP_BUILD_WORK}" "${TARGET_OUTPUT_DIR}"

    if [ ! -d "${ESP_BUILD_WORK}/.git" ]; then
        git clone -b "${ESP_GIT_BRANCH}" --recursive "${ESP_GIT_URL}" "${ESP_BUILD_WORK}"
    else
        git -C "${ESP_BUILD_WORK}" fetch origin
        git -C "${ESP_BUILD_WORK}" reset --hard "origin/${ESP_GIT_BRANCH}"
        git -C "${ESP_BUILD_WORK}" submodule update --init --recursive
    fi

    docker run --rm \
        --memory="3g" \
        --cpus="4" \
        -v "${ESP_BUILD_WORK}:/project" \
        -w /project \
        "${ESP_IDF_IMAGE}" \
        bash -c "idf.py set-target ${ESP_TARGET} && idf.py build"

    BUILT_BIN=$(find "${ESP_BUILD_WORK}/build" -maxdepth 1 -name "*.bin" \
        ! -name "bootloader.bin" ! -name "partition-table.bin" ! -name "ota_data_initial.bin" | head -n 1)

    if [ -f "${BUILT_BIN}" ]; then
        cp -f "${BUILT_BIN}" "${TARGET_OUTPUT_DIR}/${OUTPUT_BIN_NAME}"
        echo ">>> Prebuilt successfully: ${TARGET_OUTPUT_DIR}/${OUTPUT_BIN_NAME}"
    else
        echo "!!! Error: Can not found file .bin after build!"
        exit 1
    fi
}

build_esp32_prebuilt
