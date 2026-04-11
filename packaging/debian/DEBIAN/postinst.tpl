#!/bin/sh
set -e

VERSION="@@FULL_VERSION@@"

case "$1" in
    configure)
        # Generate initramfs
        if command -v update-initramfs >/dev/null 2>&1; then
            update-initramfs -c -k "${VERSION}" || true
        elif command -v dracut >/dev/null 2>&1; then
            dracut -f --kver "${VERSION}" || true
        fi

        # Update bootloader
        if command -v update-grub >/dev/null 2>&1; then
            update-grub || true
        elif command -v grub-mkconfig >/dev/null 2>&1; then
            grub-mkconfig -o /boot/grub/grub.cfg || true
        fi
        ;;
esac

exit 0
