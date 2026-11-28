LICENSE = "BSD-3-Clause"
LIC_FILES_CHKSUM = "file://LICENSE.md;md5=84b641454775df91a2bae8fdd450e2e9 \
                    file://cpp/debian/copyright;md5=40d669a2ad31adadbe5505defc10fbcc"

SRC_URI = "gitsm://github.com/mavlink/MAVSDK.git;protocol=https;branch=main"

# FILESEXTRAPATHS:prepend := "${THISDIR}/patches:"

SRCREV = "76eda3559e20e879ff47d1123bfc716803b1a5dd"

S = "${WORKDIR}/git"

DEPENDS = " \
    mavlink \
    asio \
    absl \
    libtinyxml2 \
    c-ares \
    protobuf \
    curl \
    zlib \
    picosha2 \
    re2 \
    libevents \
    grpc \
    googletest \
    openssl \
    nlohmann_json \
    libmavlike \
    liblzma \
    gtest \
    cpptrace \
"

inherit cmake

EXTRA_OECMAKE = "-DSUPERBUILD:BOOL=OFF -DDEPS_INSTALL_PATH:STRING=${RECIPE_SYSROOT}/usr"
