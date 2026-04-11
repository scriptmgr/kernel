# Maintainer: @@MAINTAINER@@
pkgname=linux-@@FULL_VERSION@@
pkgver=@@VERSION@@
pkgrel=@@RELEASE@@
pkgdesc="Linux kernel @@FULL_VERSION@@ (custom build)"
arch=('@@ARCH@@')
url="https://www.kernel.org/"
license=('GPL-2.0-only')
install=linux-@@FULL_VERSION@@.install
optdepends=('mkinitcpio: initramfs generation'
            'grub: GRUB bootloader update')

package() {
    install -Dm644 /boot/vmlinuz-@@FULL_VERSION@@    "${pkgdir}/boot/vmlinuz-@@FULL_VERSION@@"
    install -Dm644 /boot/System.map-@@FULL_VERSION@@ "${pkgdir}/boot/System.map-@@FULL_VERSION@@"
    install -Dm644 /boot/config-@@FULL_VERSION@@     "${pkgdir}/boot/config-@@FULL_VERSION@@"
    mkdir -p "${pkgdir}@@MODULES_DIR@@"
    cp -a @@MODULES_DIR@@/. "${pkgdir}@@MODULES_DIR@@/"
}
