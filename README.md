# Xiaomi 15 Ultra postmarketOS bring-up

Early, experimental Linux bring-up notes for the Xiaomi 15 Ultra (`xuanyuan`, model `25010PN30G`). The goal is to reach a small postmarketOS shell through a temporary boot while leaving Android partitions untouched.

## Current progress

- Confirmed the phone is unlocked and running Android 17 on slot `a`.
- Captured the running kernel configuration from `/proc/config.gz`.
- Built an arm64 Linux 6.6.118 kernel `Image` from the matching AOSP common-kernel tag using that configuration.
- Found MuSilicium-Xuanyuan's 508 KiB device tree. Its memory ranges are placeholders normally filled by the bootloader, and Android does not allow the ADB shell to read the live patched tree.
- Confirmed this phone's fastboot does not support `fetch`, so the existing boot partitions could not be read for analysis.
- Returned the phone to Android after read-only fastboot inspection.

## What is not ready

The built kernel is only a generic kernel image. It has not been shown to support the Xiaomi-specific hardware, and there is no postmarketOS initramfs or bootable Android boot image yet. Linux has not been booted on the phone.

## Next steps

1. Build and inspect Xiaomi's device kernel branch and device-tree sources.
2. Prepare a minimal postmarketOS initramfs and package a temporary boot image with suitable device-tree data.
3. Validate the boot image on the PC, then attempt it with `fastboot boot` only.

## Safety and repository notes

No phone partition has been flashed, erased, or otherwise written. The first Linux test will use a temporary boot command; no persistent installation is planned without a separate explicit decision.

This workspace contains local build outputs and Android-derived diagnostic files. Review the files and licensing before publishing source; do not publish captured phone partition images, private credentials, or generated binaries by default.
