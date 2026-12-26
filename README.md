# postmarketOS on the Xiaomi 15 Ultra

An experimental postmarketOS porting effort for the Xiaomi 15 Ultra (`xuanyuan`, Qualcomm SM8750). The aim is to bring up Linux userspace on the device and document the kernel, device-tree, and boot requirements so the work can be reproduced and improved by the community.

## Status

**Early bring-up; Linux has not booted on the phone yet.** There is no installable image or daily-use support.

An arm64 Linux 6.6.118 kernel image has been built from the AOSP common-kernel source using a configuration captured from the device. A device-specific build using Xiaomi's published 6.6.30 kernel sources is in progress. The first attempt reached the driver build and stopped because the public source references an omitted proprietary MCA driver directory; a local build wrapper now skips that optional component. No Xiaomi-specific kernel image has yet been produced or validated on-device, and a complete device tree and postmarketOS initramfs are still needed.

## Device

| Item | Details |
| --- | --- |
| Device | Xiaomi 15 Ultra |
| Codename | `xuanyuan` |
| SoC | Qualcomm Snapdragon 8 Elite (`SM8750`) |
| Architecture | AArch64 |
| Intended first boot | Temporary boot through fastboot |

## Current work

- Device identity and initial postmarketOS device-package scaffolding are under `port/device/testing/device-xiaomi-xuanyuan/`.
- `port/build-gki.sh` builds an arm64 kernel image from the checked-out Android common 6.6.118 source tree.
- The MuSilicium-Xuanyuan project provides a device-tree blob and related UEFI bring-up work: [Lasar105ch/MuSilicium-Xuanyuan](https://github.com/Lasar105ch/MuSilicium-Xuanyuan).
- Xiaomi's published kernel and device-tree sources are being evaluated for device-specific support. Their Android vendor device-tree data still needs to be adapted and validated for this boot path.
- `port/build-xiaomi-kernel.sh` records the current local kernel build configuration and works around missing optional source components in the public Xiaomi kernel release. The wrapper restores temporary source-tree edits when it exits.
- `port/build-xuanyuan-dt.sh` builds the Xiaomi device-tree sources against the kernel tree and copies the merged DTB outputs into the ignored local build area.

Generated kernel images, local Android diagnostics, and platform-tools are intentionally excluded from this repository. Build outputs are not release artifacts.

## Roadmap

1. Build and assess the Xiaomi device kernel and device-tree sources.
2. Create a minimal postmarketOS initramfs and package a temporary boot image.
3. Validate the image on the PC, then attempt a temporary boot on the device.
4. Document confirmed hardware support and remaining limitations as bring-up progresses.

## Testing policy

Initial device tests are intended to use `fastboot boot`, which loads an image for a temporary boot. This project does not currently provide instructions or scripts to flash or erase device partitions. Do not treat any kernel image or package in this repository as ready for installation.

## Contributing

Testing notes, device-tree analysis, kernel build fixes, and postmarketOS packaging improvements are welcome. Please include the device model and software versions used, exact commands, and complete relevant logs when reporting results. Clearly distinguish confirmed behavior from hypotheses; a successful build alone does not demonstrate a successful device boot.
