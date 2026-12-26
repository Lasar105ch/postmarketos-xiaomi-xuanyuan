# postmarketOS port files for Xiaomi 15 Ultra

This is the initial device package scaffold for `xuanyuan` (SM8750). It contains device identity and fastboot metadata only; it is not installable yet because the Linux kernel package and boot-image configuration are still being developed. The connected phone is on Android 17 with Linux 6.6.118. Its current kernel config is saved one directory above this file.

The next work is to build a Linux `Image` from the Android 15 GKI 6.6.118 source, determine how to supply the Xiaomi device tree at boot, and add the matching kernel package. Xiaomi's published device branch is 6.6.30, so its version-specific changes cannot be assumed to match the installed kernel. Nothing in this folder flashes or modifies the phone.
