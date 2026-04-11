# Template file for xbps-src
# https://github.com/void-linux/void-packages/blob/master/Manual.md

pkgname=kernel-@@FULL_VERSION@@
version=@@VERSION@@
revision=@@RELEASE@@
archs="@@ARCH@@"
short_desc="Linux kernel @@FULL_VERSION@@ (custom build)"
maintainer="@@MAINTAINER@@"
license="GPL-2.0-only"
homepage="https://www.kernel.org/"
nocross=yes

do_install() {
    vmkdir boot
    vmkdir @@MODULES_DIR@@
    vinstall /boot/vmlinuz-@@FULL_VERSION@@    644 boot
    vinstall /boot/System.map-@@FULL_VERSION@@ 644 boot
    vinstall /boot/config-@@FULL_VERSION@@     644 boot
    cp -a /@@MODULES_DIR@@/. "${DESTDIR}/@@MODULES_DIR@@/"
}

post_install() {
    if command -v dracut >/dev/null 2>&1; then
        dracut -f --kver @@FULL_VERSION@@ || true
    fi
}
