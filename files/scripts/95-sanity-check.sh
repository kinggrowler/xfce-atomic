#!/usr/bin/env bash

set -euo pipefail

# let's barf if key packages aren't installed, indicating
# something failed along the way.

packages=(
  "kernel"
  "fedora-release-xfce"
  "xorg-x11-server-Xorg"
  "lightdm"
  "xfce4-session"
  "xfce4-terminal"
  "mousepad"
)

missing=()
for pkg in "${packages[@]}"; do
  if ! rpm -q --quiet "$pkg"; then
    missing+=("$pkg")
  fi
done

if ((${#missing[@]} > 0)); then
  echo "The following packages are missing: ${missing[*]}"
  exit 1
fi
