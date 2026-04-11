post_install() {
    mkinitcpio -k @@FULL_VERSION@@ -g /boot/initramfs-@@FULL_VERSION@@.img || true
    grub-mkconfig -o /boot/grub/grub.cfg 2>/dev/null || true
}

post_upgrade() {
    post_install
}

post_remove() {
    rm -rf @@MODULES_DIR@@ || true
}
