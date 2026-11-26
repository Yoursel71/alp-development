#!/bin/sh
# QEMU 9.2 from the virt-manager Flatpak extension (alpbahOS has no system QEMU).
exec flatpak run --device=all --filesystem=home --filesystem=/tmp --filesystem=/run/media --filesystem=/mnt --command=/app/lib/extensions/Qemu/bin/qemu-system-x86_64 org.virt_manager.virt-manager "$@"
