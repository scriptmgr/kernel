#!/bin/sh
set -e

VERSION="@@FULL_VERSION@@"

case "$1" in
    remove|purge)
        # Remove initramfs before package files are deleted
        if command -v update-initramfs >/dev/null 2>&1; then
            update-initramfs -d -k "${VERSION}" || true
        fi
        ;;
    upgrade|failed-upgrade|abort-install|abort-upgrade|disappear)
        ;;
    *)
        echo "prerm called with unknown argument '$1'" >&2
        exit 1
        ;;
esac

exit 0
