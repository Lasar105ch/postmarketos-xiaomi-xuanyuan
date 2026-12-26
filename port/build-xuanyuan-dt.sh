#!/usr/bin/env bash
set -euo pipefail

kernel=/src/kernel-xuanyuan
out=/src/build-xuanyuan-consolidate-6.6.30
vendor_tree="$kernel/arch/arm64/boot/dts/vendor"

if [[ -e "$vendor_tree" || -L "$vendor_tree" ]]; then
	echo "Refusing to replace existing device-tree path: $vendor_tree" >&2
	exit 1
fi

ln -s /src/dt-xuanyuan "$vendor_tree"
cleanup() {
	rm -f "$vendor_tree"
}
trap cleanup EXIT

make -C "$kernel" O="$out" ARCH=arm64 LLVM=-18 -j6 dtbs 2>&1 | tee /input/device-tree-build.log

dtb="$out/arch/arm64/boot/dts/vendor/qcom/sun-v2-xuanyuan-sm8750-overlay.dtb"
dtbo="$out/arch/arm64/boot/dts/vendor/qcom/xuanyuan-sm8750-overlay.dtbo"
cp "$dtb" /input/xuanyuan-sm8750.dtb
cp "$dtbo" /input/xuanyuan-sm8750-overlay.dtbo
