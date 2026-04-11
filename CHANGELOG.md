# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.0] - TBD

### Added

- Initial release
- Phases 0–7: preflight, version resolution, download, configuration, patches, build,
  packaging, bootloader, and summary
- 3,900+ kernel `CONFIG_` options covering desktop, server, ARM SBC, Apple Silicon,
  RISC-V, enterprise hardware, virtualization, containers, and more
- Distro detection and native package build: `.deb`, `.rpm`, `pacman`, `apk`, `xbps`,
  `ebuild`; falls back to `make install` when packaging templates are absent
- Bootloader support: GRUB 2, systemd-boot, syslinux/extlinux, U-Boot, rEFInd, LILO,
  ZIPL (IBM Z)
- Init system support: systemd, OpenRC, runit, s6, dinit, sysvinit, GNU Shepherd
- Compiler: GCC (default) or Clang/LLVM (`--clang`)
- Optional patches: PREEMPT\_RT, XanMod, Clear Linux, BORE scheduler, custom URL/dir
- Secure Boot signing with MOK keys (auto-detected or via `SECUREBOOT_KEY`)
- Unified Kernel Image (UKI) support via `--build-uki`
- ccache integration (auto-enabled when installed)
- `--test-boot` / `--confirm-boot` safe kernel testing workflow
- `--dry-run` mode: prints all actions without executing
- `NO_COLOR` support: disables ANSI colour and emojis; plain ASCII labels in log
- Signal handling: SIGINT/SIGTERM (graceful cleanup), SIGHUP (ignore), SIGWINCH
  (redraw progress), SIGUSR1 (dump status)
- Lock file (`/var/lock/kernel-build.lock`) prevents concurrent runs
- Raw timestamped log always written to `/var/log/kernel-build.log`
- Semantic versioning (`SCRIPT_VERSION`)
- All internal functions namespaced with `__` prefix
