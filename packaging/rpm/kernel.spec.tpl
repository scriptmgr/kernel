Name:          kernel-@@FULL_VERSION@@
Version:       @@VERSION@@
Release:       @@RELEASE@@%{?dist}
Summary:       Linux kernel @@FULL_VERSION@@ (custom build)
License:       GPL-2.0-only
ExclusiveArch: @@ARCH@@

%description
Custom-built Linux kernel @@FULL_VERSION@@ compiled by kernel-build.
Includes the kernel image, System.map, .config, and all modules.

%prep
# Nothing to prepare — kernel is pre-built by install.sh

%install
mkdir -p %{buildroot}/boot
mkdir -p %{buildroot}@@MODULES_DIR@@

install -m644 /boot/vmlinuz-@@FULL_VERSION@@    %{buildroot}/boot/vmlinuz-@@FULL_VERSION@@
install -m644 /boot/System.map-@@FULL_VERSION@@ %{buildroot}/boot/System.map-@@FULL_VERSION@@
install -m644 /boot/config-@@FULL_VERSION@@     %{buildroot}/boot/config-@@FULL_VERSION@@
cp -a @@MODULES_DIR@@/. %{buildroot}@@MODULES_DIR@@/

%post
if command -v dracut >/dev/null 2>&1; then
    dracut -f --kver @@FULL_VERSION@@ || true
fi
if command -v grub2-mkconfig >/dev/null 2>&1; then
    grub2-mkconfig -o /boot/grub2/grub.cfg || true
elif command -v grub-mkconfig >/dev/null 2>&1; then
    grub-mkconfig -o /boot/grub/grub.cfg || true
elif command -v update-bootloader >/dev/null 2>&1; then
    update-bootloader --refresh || true
fi

%preun
# $1 == 0 on final removal; $1 >= 1 on upgrade
if [ "$1" -eq 0 ]; then
    if command -v kernel-install >/dev/null 2>&1; then
        kernel-install remove @@FULL_VERSION@@ /boot/vmlinuz-@@FULL_VERSION@@ || true
    fi
fi

%postun
if [ "$1" -eq 0 ]; then
    rm -rf @@MODULES_DIR@@ || true
fi

%files
/boot/vmlinuz-@@FULL_VERSION@@
/boot/System.map-@@FULL_VERSION@@
/boot/config-@@FULL_VERSION@@
%dir @@MODULES_DIR@@
@@MODULES_DIR@@/
