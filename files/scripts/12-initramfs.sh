#!/usr/bin/env bash

set -xeuo pipefail

# The base image (base-atomic) already ships the atomic dracut config
# (20-atomic-nohostonly.conf, 20-atomic-nostrip.conf, 20-atomic-bootc-ostree.conf).
# Its 20-atomic-tpm-luks.conf only adds tpm2-tss; override it to also add
# systemd-pcrextend for TPM2 PCR measurements.
# See: https://gitlab.com/fedora/bootc/base-images/-/blob/main/tier-0/initramfs.yaml

cat > /usr/lib/dracut/dracut.conf.d/20-atomic-tpm-luks.conf << 'EOF2'
# Add support for systemd-cryptsetup and tpm2-tss LUKS locking
add_dracutmodules+=" tpm2-tss systemd-pcrextend "
EOF2
