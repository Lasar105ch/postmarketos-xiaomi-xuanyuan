# Xiaomi 15 Ultra postmarketOS port

## Current state

- Device codename: `xuanyuan` (SM8750 / Snapdragon 8 Elite).
- Xiaomi kernel source is available on branch `xuanyuan-v-oss`; the checked-out tree reports Linux 6.6.30.
- The phone is running Linux 6.6.118, so the Xiaomi device branch is not the right kernel baseline for this installed build. AOSP's exact Android 15 GKI tag `android15-6.6.118_r00` is checked out at commit `5650aac9411fe9b3462b10d9f038054e94f86cbe` as a candidate baseline.
- Xiaomi device-tree source is available on the matching `kernel_devicetree` branch. Its files are Android vendor DTSI/overlay sources, not a ready-to-use upstream Linux board DTS.
- MuSilicium-Xuanyuan currently reaches its UEFI menu. The README reports that external EFI payloads return to the menu, so neither Linux nor Windows has been demonstrated through that path yet.
- The postmarketOS device tree has no existing `xuanyuan` package.
- AOSP common kernel 6.6.118 now builds an arm64 `Image` with the captured phone config after removing the vendor-only `CONFIG_UNUSED_KSYMS_WHITELIST` setting. This is a build milestone only; it does not yet include Xiaomi's SoC drivers or a bootable postmarketOS initramfs.
- MuSilicium-Xuanyuan contains a 508 KiB `xuanyuan.dtb` in both `Resources/DTBs/` and its UEFI package. Its source identifies the Qualcomm `sun` platform, but the memory `reg` is a bootloader-patched placeholder. Android denies shell access to `/sys/firmware/fdt`, so a live patched DTB has not been captured.
- The phone was temporarily rebooted to fastboot for read-only inspection, which confirmed unlocked state and slot `a`, then returned to Android with `fastboot reboot`. The device's fastboot reports `fetch` unsupported, so boot/vendor_boot/dtbo partitions were not read. No partition has been written, erased, or flashed.
- `pmbootstrap` 3.13.1 is available in the Ubuntu 24.04 WSL distro. postmarketOS does not officially support WSL, so build and image results there need to be treated as provisional.
- A first device package scaffold is in `port/device/testing/device-xiaomi-xuanyuan/`. It has identity and fastboot metadata only; it does not yet include a kernel or make an installable image.
- Google Android platform-tools are unpacked under `platform-tools/`. ADB now sees the unlocked `xuanyuan` phone. Read-only properties report model `25010PN30G`, EEA build `OS4.0.8.0.XOAEUXM`, Android 17, active slot `_a`, and Linux `6.6.118-android15-8`.
- `/proc/config.gz` was readable and saved as `port/config-xuanyuan-current.gz` and `port/config-xuanyuan-current`. It confirms an arm64 GKI-style config with EFI stub, initramfs, modules, and OF/DT support enabled.
- The phone has `boot_a/b`, `vendor_boot_a/b`, `init_boot_a/b`, and `dtbo_a/b` partitions. We listed names only; no partition contents were read or changed.

## First milestone

Build a postmarketOS root filesystem and a temporary boot image, then get the phone to a Linux shell. Keep initial on-device tests temporary with `fastboot boot`; do not write boot or system partitions during bring-up.

## Open technical work

1. Build and inspect the Xiaomi device kernel branch and its DT sources; compare its output and required modules with the successful common-kernel build.
2. Build a minimal postmarketOS initramfs and package a temporary Android boot image with the needed DT data.
3. Validate the image on the PC, then use only `fastboot boot` for the first on-device attempt. Keep the phone's partitions unchanged.

## Checks completed

- `APKBUILD` shell syntax check passed.
- The `deviceinfo` file checksum in `APKBUILD` matches.
- The pmbootstrap CLI parser check is pending because the WSL distro is missing `kpartx`; a container-based attempt was interrupted during Ubuntu package setup.

## Local source checkouts

The WSL home directory contains shallow checkouts of pmbootstrap, pmaports, the Xiaomi kernel source, the Xiaomi device-tree source, and MuSilicium-Xuanyuan under `~/src/`.
