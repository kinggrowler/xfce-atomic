[![bluebuild build badge](https://github.com/kinggrowler/xfce-atomic/actions/workflows/build.yml/badge.svg)](https://github.com/kinggrowler/xfce-atomic/actions/workflows/build.yml)

# XFCE Atomic

An unofficial [Fedora Atomic Desktop](https://fedoraproject.org/atomic-desktops/)
image with Xorg and the XFCE desktop, built with [BlueBuild](https://blue-build.org/)
on top of Fedora's `quay.io/fedora-ostree-desktops/base-atomic` image.

This repo is in no way an official Fedora repo, but created solely by me,
@kinggrowler! You should absolutely not use this unless you truly know what you
are doing. You should really really use an official Fedora Atomic Desktop variant.

The image serves two purposes:

- an up-to-date XFCE desktop on Fedora Atomic
- a base for other custom atomic images

## Installation

> [!WARNING]
> This is an experimental image. Pin your current deployment first
> (`sudo ostree admin pin 0`) so you can roll back.

From an existing Fedora Atomic installation, first rebase to the unsigned
image so the signing policy for this image gets installed:

```
rpm-ostree rebase ostree-unverified-registry:ghcr.io/kinggrowler/xfce-atomic:latest
systemctl reboot
```

Then rebase to the signed image:

```
rpm-ostree rebase ostree-image-signed:docker://ghcr.io/kinggrowler/xfce-atomic:latest
systemctl reboot
```

## Verification

Images are signed with [Sigstore](https://www.sigstore.dev/)'s
[cosign](https://github.com/sigstore/cosign). Verify the signature with the
`cosign.pub` key from this repository:

```
cosign verify --key cosign.pub ghcr.io/kinggrowler/xfce-atomic
```

## Using as a base image

In your own BlueBuild recipe:

```yaml
base-image: ghcr.io/kinggrowler/xfce-atomic
image-version: latest
```

## Repository layout

- `recipes/xfce-atomic.yaml`: the BlueBuild recipe (base image, packages, modules)
- `files/scripts/`: build-time scripts run by the recipe's `script` module, in the
  order listed in the recipe
- `.github/workflows/build.yml`: scheduled build every 4 days, plus cleanup of old
  images in the registry

## Building locally

Install the [BlueBuild CLI](https://blue-build.org/how-to/local/) and run:

```
bluebuild build recipes/xfce-atomic.yaml
```

Or just generate the `Containerfile` to inspect it:

```
bluebuild generate -o Containerfile recipes/xfce-atomic.yaml
```

## Updating to a new Fedora release

Bump `image-version` in `recipes/xfce-atomic.yaml`.
