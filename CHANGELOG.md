# Changelog

## 2026-12-02: major refactor
#
## Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>

This release simplifies the repo. It removes everything that only repeats
what the `quay.io/fedora-ostree-desktops/base-atomic` image already ships,
fixes a preset bug, and removes files left over from Fedora's upstream
`workstation-ostree-config` repo.

All "already in the base image" claims below were checked against
`base-atomic:45` build `45.20261202.0` (amd64). The result was verified with a
local BlueBuild build: all recipe packages are installed, the presets are
correct, and the initramfs contains `systemd-pcrextend`.

### Fixed

- **The base image's 81-atomic-desktop.preset was being overwritten.** 11-bootupd.sh replaced it with
  a single line enabling only bootloader-update.service. Images still had all four services enabled,
  because preset-all ran before the overwrite. But the shipped preset file no longer listed
  fedora-third-party-refresh, fedora-atomic-desktop-appstream-cache-refresh or
  fedora-atomic-desktop-mandb-update, so any later preset-all, for example in a derived image,
  would have disabled them. Removing the script restores the base image's file.

- **Presets were applied in the wrong order.** `10-core.sh` reset
  `/etc/systemd/system` and ran `systemctl preset-all` before later scripts
  added preset files, so those presets were never applied. The preset step now
  runs last, in the new `90-presets.sh`.
- **Stale `/etc/passwd` and `/etc/group` overlay removed.** The `files/system/etc/`
  copies held outdated accounts (`dockerroot`, `kube`, `etcd`, `cockpit-ws`,
  `nfsnobody`, `systemd-bus-proxy`), and some had UIDs/GIDs that may not match
  Fedora 45. They were copied over the base image's files, and every derived
  image inherited them. The `files` module was removed from the recipe with them.
- **`02-base-packages.sh` used `#!/bin/sh` but needed bash.** It used bash
  arrays and `pipefail`, and only worked because `/bin/sh` is bash on Fedora.
  The script has since been removed (see below).

### Changed

- **XFCE package list moved into the recipe.** The 82 packages from
  `files/scripts/02-base-packages.json` are now in the `rpm-ostree` module's
  `install` list. They used to be installed by `02-base-packages.sh` through
  `dnf5` and a `jq` query. Everything now installs through one module.
  - `rpm-ostree` is stricter than `dnf5`. It fails the build when a requested
    package can't be installed; `dnf5` silently skipped such packages.
- **`12-initramfs.sh` trimmed** to the one setting the base image doesn't have.
  It now overrides `20-atomic-tpm-luks.conf` to add `systemd-pcrextend`
  alongside `tpm2-tss`. The nohostonly and nostrip dracut configs are already
  in the base.
- **`95-sanity-check.sh` checks more packages:** `kernel`,
  `xorg-x11-server-Xorg`, `lightdm` and `xfce4-session`, in addition to the
  previous three.
- **All scripts use `#!/usr/bin/env bash`** and consistent `set` options.
- **README rewritten for this repo.** It covers:
  - what the image is
  - how to rebase to it (unsigned first, then signed)
  - how to check the signature with `cosign.pub`
  - how to use it as a base image
  - the repo layout
  - local builds with the BlueBuild CLI
  - how to move to a new Fedora release

  The old README text came from upstream: Silverblue, pungi,
  `just compose-legacy`, and branching steps.
- **`.gitignore` updated for this repo.** Entries for upstream rpm-ostree
  compose output were dropped. It now ignores:
  - BlueBuild local output (`/Containerfile`, `/.bluebuild*`)
  - ISOs
  - build logs (`*.log`)
  - exported images (`*.tar`)
  - cosign private keys
  - editor swap files

### Removed

- **Packages the base image already provides** (37 entries): the kernel
  packages, `fedora-release-ostree-desktop`, the portals, `git-core`/`-doc`,
  `nss-altfiles`, podman/buildah/skopeo, `fuse-overlayfs`, `systemd-container`,
  `ncurses`, flatpak, `fedora-repos-archive`, `langpacks-en`, the filesystem
  tools, the printer drivers, `bootc`, `dnf5`/`dnf5-plugins`, `efibootmgr`,
  grub2/shim and `qemu-user-static-aarch64`.
- **`NetworkManager-vpnc-gnome`.** The base image's NetworkManager
  (`1.58.1-3.fc45`) obsoletes it, so `rpm-ostree` refused to install it. The
  old `dnf5` script had been skipping it without an error, so images already
  lacked it.
- **Scripts that repeated what the base image already does:**
  - `01-base-main.sh`: the kernel-install `layout=ostree` setting and the dnf5
    `installonlypkgs` setting.
  - `10-core.sh`: the persistent journald config and the cups smb backend
    symlink. It also contained two obsolete steps: the `glibc_post_upgrade`
    loop and removing `ostree-boot/loader`.
  - `11-bootupd.sh`: the `bootloader-update.service` drop-in, its preset, and
    the SELinux permissive setting for `bootupd_t`. This script also caused the
    preset bug above.
  - `13-sysroot-ro.sh` and `14-composefs.sh`: the read-only sysroot and
    composefs settings in `prepare-root.conf`.
- **`02-base-packages.sh` and `02-base-packages.json`**, replaced by the
  recipe's package list.
- **Leftovers from upstream `workstation-ostree-config`.** `justfile`,
  `comps-sync.py` and `comps-sync-exclude-list.yml` expected treefiles that
  don't exist in this repo, so none of them worked.

### Kept on purpose

These packages are not in the base image, and the recipe still installs them:
`qemu-user-static` (the all-architectures metapackage), `slirp4netns`, `fuse`,
`fuse-libs`, `fedora-repos-ostree`, `PackageKit-glib` and `fedora-release-xfce`.
