# Copyright kernel-build contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Custom-built Linux kernel @@FULL_VERSION@@"
HOMEPAGE="https://www.kernel.org/"
SRC_URI=""

LICENSE="GPL-2"
SLOT="@@FULL_VERSION@@"
KEYWORDS="@@ARCH@@"

RDEPEND=""
DEPEND=""

src_install() {
    # Boot files
    insinto /boot
    doins /boot/vmlinuz-@@FULL_VERSION@@
    doins /boot/System.map-@@FULL_VERSION@@
    doins /boot/config-@@FULL_VERSION@@

    # Modules — cp is required; doins doesn't handle deep trees correctly
    dodir @@MODULES_DIR@@
    cp -r @@MODULES_DIR@@/. "${D}@@MODULES_DIR@@/"
}

pkg_postinst() {
    if command -v dracut >/dev/null 2>&1; then
        dracut -f --kver @@FULL_VERSION@@ || true
    elif command -v genkernel >/dev/null 2>&1; then
        genkernel --install initramfs \
            --kernel-config=/boot/config-@@FULL_VERSION@@ || true
    fi

    if command -v grub-mkconfig >/dev/null 2>&1; then
        grub-mkconfig -o /boot/grub/grub.cfg || true
    elif command -v grub2-mkconfig >/dev/null 2>&1; then
        grub2-mkconfig -o /boot/grub2/grub.cfg || true
    fi
}

pkg_postrm() {
    rm -rf @@MODULES_DIR@@ || true
}
