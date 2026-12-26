#!/usr/bin/env bash
set -euo pipefail

kernel=/src/kernel-xuanyuan
out=/src/build-xuanyuan-consolidate-6.6.30
created_kconfigs=()
mca_kconfig="$kernel/drivers/power/supply/Kconfig"
mca_backup="$out/power-supply.Kconfig.original"
mca_patched=0
rsmc_makefile="$kernel/drivers/rsmc/Makefile"
rsmc_backup="$out/rsmc.Makefile.original"
rsmc_patched=0
supply_makefile="$kernel/drivers/power/supply/Makefile"
supply_backup="$out/power-supply.Makefile.original"
supply_patched=0

# The published branch references these optional driver Kconfigs but omits
# its hardware-ID driver directory. An empty stub keeps that option disabled.
for relative in drivers/misc/hwid/Kconfig; do
	kconfig="$kernel/$relative"
	if [[ ! -e "$kconfig" ]]; then
		mkdir -p "$(dirname "$kconfig")"
		: > "$kconfig"
		created_kconfigs+=("$kconfig")
	fi
done

cleanup() {
	set +e
	if [[ "$mca_patched" == 1 ]]; then
		cp "$mca_backup" "$mca_kconfig"
	fi
	if [[ "$rsmc_patched" == 1 ]]; then
		cp "$rsmc_backup" "$rsmc_makefile"
	fi
	if [[ "$supply_patched" == 1 ]]; then
		cp "$supply_backup" "$supply_makefile"
	fi
	for kconfig in "${created_kconfigs[@]}"; do
		rm -f "$kconfig"
		rmdir "$(dirname "$kconfig")" 2>/dev/null || true
	done
}
trap cleanup EXIT

mkdir -p "$out"
cp "$mca_kconfig" "$mca_backup"
mca_patched=1
# The MCA driver is a broken symlink into Xiaomi's unpublished proprietary
# source tree. Omit only its Kconfig reference for this generic build.
sed -i '/source "drivers\/power\/supply\/mca\/Kconfig"/d' "$mca_kconfig"
cp "$supply_makefile" "$supply_backup"
supply_patched=1
# The matching Makefile also enters the omitted proprietary MCA directory.
sed -i '/obj-$(CONFIG_XM_POWER_SUPPLY).*mca\//d' "$supply_makefile"

cp "$rsmc_makefile" "$rsmc_backup"
rsmc_patched=1
# The source release unconditionally builds this optional module even though
# its dependency is not exported. Respect its Kconfig symbol for this build.
sed -i 's/^obj-m += rsmc_driver.o/obj-$(CONFIG_CETC_RSMC) += rsmc_driver.o/' "$rsmc_makefile"

make -C "$kernel" O="$out" ARCH=arm64 LLVM=-18 gki_defconfig
KCONFIG_CONFIG="$out/.config" "$kernel/scripts/kconfig/merge_config.sh" -m -r -y -O "$out" \
	"$out/.config" \
	"$kernel/arch/arm64/configs/vendor/sun_perf.config" \
	"$kernel/arch/arm64/configs/vendor/xuanyuan_perf.config" \
	"$kernel/arch/arm64/configs/consolidate.fragment" \
	"$kernel/arch/arm64/configs/vendor/sun_consolidate.config" \
	"$kernel/arch/arm64/configs/vendor/xuanyuan_consolidate.config"
make -C "$kernel" O="$out" ARCH=arm64 LLVM=-18 olddefconfig
grep -q '^CONFIG_ARCH_SUN=y$' "$out/.config"
"$kernel/scripts/config" --file "$out/.config" --enable DEVTMPFS --enable DEVTMPFS_MOUNT
"$kernel/scripts/config" --file "$out/.config" --disable CETC_RSMC
make -C "$kernel" O="$out" ARCH=arm64 LLVM=-18 olddefconfig
make -C "$kernel" O="$out" ARCH=arm64 LLVM=-18 -j6 Image 2>&1 | tee /input/kernel-vendor-build.log

cp "$out/arch/arm64/boot/Image" /input/Image-xuanyuan-6.6.30
cp "$out/.config" /input/config-xuanyuan-6.6.30-resolved
