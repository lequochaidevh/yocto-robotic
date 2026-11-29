SUMMARY = "Prebuilt ESP32-S Firmware"
LICENSE = "CLOSED"

# FILESEXTRAPATHS:prepend := "${THISDIR}/prebuilt:"
# FILESEXTRAPATHS:prepend := "${META_HARIS_PREBUILT_DIR}/firmware/esp:"
FILESEXTRAPATHS:prepend := "/workdir/prebuilt:"

SRC_URI = "file://esp32s-fc-fw.bin"

S = "${WORKDIR}"

do_install() {
    install -d ${D}${nonarch_base_libdir}/firmware
    install -m 0644 ${WORKDIR}/esp32s-fc-fw.bin ${D}${nonarch_base_libdir}/firmware/
}

FILES:${PN} += "${nonarch_base_libdir}/firmware/esp32s-fc-fw.bin"
