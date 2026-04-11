# Contributor: @@MAINTAINER@@
# Maintainer:  @@MAINTAINER@@
pkgname=kernel-@@FULL_VERSION@@
pkgver=@@VERSION@@
pkgrel=@@RELEASE@@
pkgdesc="Linux kernel @@FULL_VERSION@@ (custom build)"
url="https://www.kernel.org/"
arch="@@ARCH@@"
license="GPL-2.0-only"
options="!strip!check!tracedeps"

build() {
    : # kernel is pre-built by install.sh
}

package() {
    mkdir -p "$pkgdir"/boot "$pkgdir"@@MODULES_DIR@@
    install -m644 /boot/vmlinuz-@@FULL_VERSION@@    "$pkgdir"/boot/
    install -m644 /boot/System.map-@@FULL_VERSION@@ "$pkgdir"/boot/
    install -m644 /boot/config-@@FULL_VERSION@@     "$pkgdir"/boot/
    cp -a @@MODULES_DIR@@/. "$pkgdir"@@MODULES_DIR@@/
}

post_install() {
    if command -v mkinitfs >/dev/null 2>&1; then
        mkinitfs -k @@FULL_VERSION@@ || true
    elif command -v dracut >/dev/null 2>&1; then
        dracut -f --kver @@FULL_VERSION@@ || true
    fi
    update-extlinux 2>/dev/null || true
}

post_upgrade() {
    post_install
}

pre_deinstall() {
    rm -rf @@MODULES_DIR@@ || true
}
