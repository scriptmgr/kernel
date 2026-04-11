# kernel-build

A universal Linux kernel build script — downloads, compiles, packages, installs, and sets as
default the latest (or any pinned) Linux kernel on **any** Linux distribution.

## About

`install.sh` is a single self-contained Bash script that automates the full lifecycle of a
custom kernel build:

- **Fetches** the latest stable (or any pinned) kernel from kernel.org
- **Configures** a comprehensive `.config` covering 3,900+ options — desktop, laptop, server,
  ARM SBC, Apple Silicon, RISC-V, enterprise hardware, virtualization, containers, and more
- **Builds** with GCC or Clang, with optional RT patch, XanMod, Clear Linux, or BORE patches
- **Installs** the kernel and modules directly (`make install` + `make modules_install`)
- **Updates** the bootloader (GRUB 2, systemd-boot, syslinux, U-Boot, rEFInd, LILO, ZIPL)
- **Sets** the new kernel as the default boot entry
- **Prunes** old kernels, keeping the last 2 (configurable via `KEEP_KERNELS`)

Optionally, when `--create-package` is set and the `packaging/` templates are present
(requires cloning the repo), the script can also produce a native distro package
(`.deb`, `.rpm`, `pacman`, `apk`, …) for distribution to other machines.

Pretty emoji output on the console, raw timestamped text in the log. `NO_COLOR=1` (or
`--no-color`) disables both colour and emojis — plain ASCII labels only. Output piped to
a non-TTY disables colour automatically. Runs as root. Fully resumable — a lock file
prevents concurrent runs.

Handles `SIGINT`/`SIGTERM` (graceful cleanup), `SIGHUP` (ignored — continues building),
`SIGWINCH` (redraws progress to fit terminal), `SIGUSR1` (dumps status to log).

**Supported architectures:** x86\_64, AArch64, ARM (32-bit), RISC-V, s390x, PowerPC

**Supported distros:** Debian, Ubuntu, Fedora, RHEL, CentOS, Arch, Manjaro, openSUSE,
Alpine, Void, Gentoo, Artix, Devuan, Slackware, Solus, MX Linux, and more.
Immutable distros (Fedora Silverblue, openSUSE MicroOS, NixOS, Guix, Clear Linux) are
detected and abort with instructions — they manage kernels differently.

**Supported bootloaders:** GRUB 2, systemd-boot, syslinux/extlinux, U-Boot (FIT image),
rEFInd, LILO, ZIPL (IBM Z)

**Supported init systems:** systemd, OpenRC, runit, s6, dinit, sysvinit, GNU Shepherd

---

## Production

### Requirements

- Root access (`sudo -i` or run as root)
- Internet connection (kernel.org download)
- ~15 GB free disk space (source + build artefacts)
- ~30–90 min build time (depending on CPU; ccache dramatically speeds rebuilds)

Build dependencies are installed automatically. On unknown package managers the script
validates that all required tools are already present and aborts with a clear list of
anything missing.

### Quick start — latest stable kernel

> **Note:** Replace `your-org` with your actual GitHub username or organisation.

```bash
curl -fsSL https://raw.githubusercontent.com/your-org/kernel-build/main/install.sh | sudo bash
```

Or clone and run locally (recommended):

```bash
git clone https://github.com/your-org/kernel-build.git
cd kernel-build
sudo ./install.sh
```

### Pin a specific version

```bash
# Latest in the 6.x series
VERSION=6 sudo ./install.sh

# Specific minor series
VERSION=6.14 sudo ./install.sh

# Exact patch release
VERSION=6.13.7 sudo ./install.sh

# Latest LTS kernel
VERSION=lts sudo ./install.sh

# Release candidate
RC=2 sudo ./install.sh
VERSION=7 RC=1 sudo ./install.sh
```

### Flags

All env vars can also be passed as flags. Flags take precedence over env vars.

```bash
sudo ./install.sh --help                   # Usage
sudo ./install.sh --version                # Script version + latest kernel
sudo ./install.sh --dry-run                # Print every action, execute nothing
sudo ./install.sh --no-color               # Plain ASCII, no emojis
sudo ./install.sh --verbose                # Echo every make invocation (V=1)
sudo ./install.sh --debug                  # set -x + verbose diagnostics
sudo ./install.sh --jobs 8                 # Parallel make jobs (default: nproc)
sudo ./install.sh --kernel-version 6.14    # Pin kernel version
sudo ./install.sh --clang                  # Build with Clang/LLVM
sudo ./install.sh --rt                     # Apply PREEMPT_RT patch
sudo ./install.sh --xanmod                 # Apply XanMod patches
sudo ./install.sh --bore                   # Apply BORE scheduler patch
sudo ./install.sh --menuconfig             # Open menuconfig before build
sudo ./install.sh --clean                  # make mrproper before config
sudo ./install.sh --build-only             # Build, do not install
sudo ./install.sh --build-uki              # Build Unified Kernel Image (.efi)
sudo ./install.sh --enable-rust            # Rust support (kernel ≥ 6.1)
sudo ./install.sh --install-tools          # Also build perf + bpftool
sudo ./install.sh --skip-bootloader        # Skip bootloader update (Phase 6)
sudo ./install.sh --force                  # Override BUILD_ONLY auto-set
sudo ./install.sh --create-package         # Also build a distro package (requires repo clone)
sudo ./install.sh --test-boot              # One-shot grub-reboot test (GRUB only)
sudo ./install.sh --confirm-boot           # After reboot: verify + make permanent
```

### Safe kernel testing workflow

```bash
# 1. Install new kernel and queue a one-shot test boot (GRUB only)
sudo ./install.sh --test-boot

# 2. Reboot into the new kernel
sudo reboot

# 3. After reboot — verify new kernel is running and make it permanent
sudo ./install.sh --confirm-boot
# Reports: ✅ Kernel 6.14.2-custom confirmed as default
# Or:      ⚠️  Expected 6.14.2, running 6.13.7 — reverting bootloader default
```

For non-GRUB bootloaders, omit `--test-boot` — the new kernel is set as default
immediately, and `--confirm-boot` still verifies + reverts if something went wrong.

### Environment variables

| Variable | Default | Description |
|---|---|---|
| `VERSION` | `latest` | `latest`, `stable`, `lts`, `next`, `<major>`, `<major.minor>`, `<major.minor.patch>`, or `git` |
| `RC` | unset | Release candidate number, or `git` to clone instead of tarball |
| `KERNEL_VERSION` | (derived) | Exact version override — bypasses resolution logic |
| `LOCALVERSION` | `-custom` | Kernel name suffix; avoids collision with distro kernels |
| `TARGET_ARCH` | (host arch) | Cross-compile target: `arm64`, `x86_64`, `riscv64`, … |
| `CROSS_COMPILE` | (auto-derived) | Toolchain prefix, e.g. `aarch64-linux-gnu-`; auto-set from `TARGET_ARCH` if unset |
| `USE_CLANG` | unset | `1` → build with Clang/LLVM (`LLVM=1 LLVM_IAS=1`) |
| `ENABLE_RUST` | unset | `1` → install Rust toolchain and enable `CONFIG_RUST=y` (≥6.1) |
| `RT_PATCH` | unset | `1` → apply PREEMPT\_RT patch (no-op on ≥6.12 where RT is mainline) |
| `XANMOD` | unset | `1` → apply XanMod patches (BBR3, futex2, …) |
| `BORE_SCHED` | unset | `1` → apply BORE scheduler patch |
| `CLEAR_LINUX` | unset | `1` → apply Intel Clear Linux performance patches (x86\_64 only) |
| `CUSTOM_PATCH_URL` | unset | URL to a `.patch` or `.tar.gz` of patches to apply |
| `PATCHES_DIR` | `./patches` | Directory of `.patch` files to apply; set to `""` to skip |
| `BASE_CONFIG` | (auto) | Path to a `.config` seed file instead of `/proc/config.gz` |
| `MENUCONFIG` | unset | `1` → open `make menuconfig` before building |
| `CLEAN_BUILD` | unset | `1` → run `make mrproper` before config phase |
| `JOBS` | `$(nproc)` | Parallel make jobs |
| `USE_CCACHE` | `1` | `0` → disable ccache even when installed |
| `CCACHE_DIR` | `~/.ccache` | ccache cache directory |
| `BUILD_ONLY` | unset | `1` → build without installing or updating bootloader |
| `BUILD_UKI` | unset | `1` → build a Unified Kernel Image (`.efi`) via `ukify` |
| `CREATE_PACKAGE` | unset | `1` → build a distro package after install (requires `packaging/` templates from repo clone) |
| `FORCE_INSTALL` | unset | `1` → install even when `BUILD_ONLY` is auto-set |
| `INSTALL_TOOLS` | unset | `1` → build and install `perf` and `bpftool` after install |
| `KEEP_KERNELS` | `2` | Number of old kernel versions to keep in `/boot` |
| `SKIP_BOOTLOADER` | unset | `1` → skip bootloader update (auto-set in containers/CI) |
| `TEST_BOOT` | unset | `1` → use `grub-reboot` for a one-shot next-boot test |
| `KERNEL_CMDLINE` | (existing) | Kernel command line for the new bootloader entry |
| `SECUREBOOT_KEY` | (auto) | Path to MOK private key for Secure Boot signing |
| `KERNEL_SRC_DIR` | `/usr/src` | Where to extract/clone kernel source |
| `LOG_FILE` | `/var/log/kernel-build.log` | Log file path (raw text, always written) |
| `MAINTAINER` | `kernel-build <kernel-build@localhost>` | Maintainer field in generated packages |
| `VERBOSE` | unset | `1` → pass `V=1` to all make invocations |
| `DRY_RUN` | unset | `1` → print all actions without executing |
| `NO_COLOR` | unset | Any value → disable colour and emojis |
| `GIT_STABLE` | unset | `1` → clone the stable tree instead of Linus's mainline |
| `GIT_BRANCH` | `master` | Branch/tag when using git clone mode |
| `GIT_COMMIT` | unset | Pin git build to exact commit SHA |
| `POST_BUILD_HOOK` | unset | Path to a script run after successful `make` |
| `PRE_BUILD_HOOK` | unset | Path to a script run immediately before `make` |

### What the script does

```
Phase 0  Preflight      — detect distro, init, bootloader; install build deps; acquire lock
Phase 1  Version        — resolve version via kernel.org JSON API (or git)
Phase 2  Download       — fetch tarball + GPG signature; verify; extract
Phase 3  Configuration  — apply 3,900+ CONFIG_ options via scripts/config; make olddefconfig
Phase 3a Patches        — apply RT / XanMod / Clear Linux / BORE / custom patches (optional)
Phase 4  Build          — make bzImage + modules (+ dtbs on ARM)
Phase 5  Install        — make modules_install + make install; prune old kernels (keep 2)
Phase 5p Package        — build .deb / .rpm / PKGBUILD / apk / ebuild (--create-package only)
Phase 6  Bootloader     — update GRUB / systemd-boot / U-Boot / rEFInd / ZIPL entry
Phase 7  Summary        — print installed version, boot entry, log location
```

---

## Development

### Repository layout

```
install.sh                              # The script (self-contained for core workflow)
patches/                                # Drop .patch files here — applied in Phase 3a
packaging/                              # Required only when building distro packages
  debian/DEBIAN/
    control.tpl                         # Package metadata
    postinst.tpl                        # initramfs + bootloader update on install
    prerm.tpl                           # Module cleanup on remove
  rpm/
    kernel.spec.tpl                     # rpmbuild spec
  arch/
    PKGBUILD.tpl                        # makepkg PKGBUILD
  alpine/
    APKBUILD.tpl                        # abuild APKBUILD
  void/
    template.tpl                        # xbps-src template
  gentoo/
    kernel-custom.ebuild.tpl            # Portage ebuild
  uboot/
    kernel.its.tpl                      # U-Boot FIT image source
CHANGELOG.md
LICENSE.md
README.md                               # Keep in sync with install.sh
.github/workflows/
  lint.yml                              # ShellCheck on every PR
  release.yml                           # Daily build + publish pre-built packages
```

> **Note:** `install.sh` works standalone (e.g. `curl | bash`) for the core kernel
> build + install workflow. The `packaging/` templates are only needed when you want
> to produce a proper `.deb`, `.rpm`, `pacman`, etc. package — clone the repo for that.

### Pre-built packages (GitHub Releases)

Pre-built `.deb` and `.rpm` packages for **x86_64** and **arm64** are published
automatically via GitHub Actions whenever a new stable kernel is released.

**Release naming:**

| Item | Format | Example |
|---|---|---|
| Git tag | `{kernelversion}` | `6.14.2` |
| Release title | `Kernel {kernelversion}` | `Kernel 6.14.2` |
| Asset filename | `{org}-{kernelversion}-{arch}.{ext}` | `myorg-6.14.2-x86_64.deb` |

If a release for the same kernel version already exists (e.g. due to a config fix),
the workflow deletes and recreates the tag and release automatically.

**Install a pre-built package:**

```bash
# Debian / Ubuntu
curl -LO https://github.com/your-org/kernel-build/releases/latest/download/your-org-6.14.2-x86_64.deb
sudo dpkg -i your-org-6.14.2-x86_64.deb

# Fedora / RHEL / openSUSE
curl -LO https://github.com/your-org/kernel-build/releases/latest/download/your-org-6.14.2-x86_64.rpm
sudo rpm -Uvh your-org-6.14.2-x86_64.rpm
```

**Trigger a manual rebuild:**

Go to **Actions → Release Kernel Packages → Run workflow**.
Check _Force rebuild_ to re-release the current kernel version with updated config.

### Running locally without installing

```bash
# Dry run — see every action without side effects
DRY_RUN=1 sudo ./install.sh

# Build only, don't install or touch bootloader
BUILD_ONLY=1 sudo ./install.sh

# Verbose make output
VERBOSE=1 sudo ./install.sh VERSION=6.14
```

### Logs and debugging

| Artefact | Location |
|---|---|
| Console output | Pretty, coloured, emoji (unless `NO_COLOR=1`) |
| Log file | `/var/log/kernel-build.log` — raw text, timestamped, no ANSI |
| Lock file | `/var/lock/kernel-build.lock` — removed on clean exit |
| Build artefacts | `$KERNEL_SRC_DIR/linux-<version>/` |
| Resume state | `/var/tmp/kernel-build-state-<version>` |

```bash
# Follow the log in another terminal
tail -f /var/log/kernel-build.log
```

### Kernel config policy

- **`=y`**: boot-path essentials (ACPI, EFI, root FS, crypto for module sig, networking core)
- **`=m`**: all GPU drivers, most hardware drivers, most filesystems
- **`=n`**: `TRIM_UNUSED_KSYMS`, `MODULE_SIG_FORCE` (preserves DKMS / NVIDIA / ZFS)
- ZFS and NVIDIA are always DKMS-only (licence incompatibility with mainline)
- `scripts/config` is used for all options — idempotent, later writes win

### Contributing

1. Fork → branch → PR
2. Test on at least one distro before opening a PR
3. Keep README.md in sync with any new env vars or behaviour changes
4. The log must remain plain text — no ANSI codes in `LOG_FILE`

### Licence

MIT
