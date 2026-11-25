#!/usr/bin/env bash

set -xeuo pipefail

# Undo RPM scripts enabling units; we want the presets to be canonical
# https://github.com/projectatomic/rpm-ostree/issues/1803
# This runs after all other scripts so that any preset files they add
# are honoured. Same approach as the base image (base-atomic) build.
rm -rf /etc/systemd/system/*
systemctl preset-all
rm -rf /etc/systemd/user/*
systemctl --user --global preset-all
