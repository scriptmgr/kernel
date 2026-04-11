#!/bin/sh
set -e

VERSION="@@FULL_VERSION@@"

case "$1" in
    remove|purge)
        # Remove module directory after package files are deleted
        rm -rf "/lib/modules/${VERSION}" || true

        # Remove boot files
        rm -f "/boot/vmlinuz-${VERSION}" \
              "/boot/System.map-${VERSION}" \
              "/boot/config-${VERSION}" || true

        # Regenerate bootloader
        if command -v update-grub >/dev/null 2>&1; then
            update-grub || true
        elif command -v grub-mkconfig >/dev/null 2>&1; then
            grub-mkconfig -o /boot/grub/grub.cfg || true
        fi
        ;;
    upgrade|failed-upgrade|abort-install|abort-upgrade|disappear)
        ;;
    *)
        echo "postrm called with unknown argument '$1'" >&2
        exit 1
        ;;
esac

exit 0
