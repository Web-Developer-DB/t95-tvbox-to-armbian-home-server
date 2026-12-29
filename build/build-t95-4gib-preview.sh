#!/usr/bin/env bash
# Build the H616-T95MAX-AXP313A-V3.0 microSD preview from the public v1.0.1 image.
# Reuse the complete v1.0.1 TOC0 SPL. Only U-Boot proper changes.
set -euo pipefail
umask 077

project=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
work="$project/build/work/t95-4gib-preview"
downloads="$work/downloads"
release_id=v1.0.2-4gib-preview.1
asset_prefix=T95-H616-AXP313A-Armbian-26.8.4-6.18.48
release_url=https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/releases/download/v1.0.1
base_image="$asset_prefix-v1.0.1.img"
base_loader=T95-H616-AXP313A-u-boot-sunxi-with-spl.bin
base_image_sha=849ec697bca90c07537b4b71bad350c9a05854ac8287fc960483d3bf0d0b7cf4
base_loader_sha=6c408cc237f7e7514ed4307f087f9305f3447f70f9893ae52e1f290f6613ed6a
u_boot_commit=25049ad560826f7dc1c4740883b0016014a59789
u_boot_archive_sha=18c2b8d88fc212c40891022144a9b3f7620356402c4f0296d8fdad25bad13bf9
loader_offset=8192
spl_size=40960
fit_offset=$((loader_offset + spl_size))
export SOURCE_DATE_EPOCH=1712055538

die() { printf 'ABBRUCH: %s\n' "$*" >&2; exit 1; }
sha() { sha256sum -- "$1" | cut -d ' ' -f1; }
verify() { [[ $(sha "$1") == "$2" ]] || die "Prüfsumme stimmt nicht: $1"; }

download() {
    local url="$1" file="$2" expected="$3"
    if [[ ! -f "$file" ]]; then
        curl -fsSL --retry 2 -o "$scratch/download" "$url"
        verify "$scratch/download" "$expected"
        mv -- "$scratch/download" "$file"
    fi
    verify "$file" "$expected"
}

[[ $# -eq 0 ]] || die 'Aufruf: bash build/build-t95-4gib-preview.sh'
output="$project/release-assets/$release_id"
[[ ! -e "$output" ]] || die "Ausgabe existiert bereits: $output"
mkdir -p "$downloads"
scratch=$(mktemp -d "$work/preview.XXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
source_dir="$scratch/u-boot"
result="$scratch/release"
audit="$scratch/audit"
filename="$asset_prefix-$release_id.img"
image="$audit/$filename"
archive="$downloads/u-boot-$u_boot_commit.tar.gz"
loader="$source_dir/u-boot-sunxi-with-spl.bin"
mkdir -p "$source_dir" "$result" "$audit"

printf 'Prüfe v1.0.1 und U-Boot-Quellen ...\n'
download "$release_url/$base_image.xz" "$downloads/$base_image.xz" \
    7ee95cce0d686422a61360a605587a5509046e86ebf6a64afcbc3c77dccc9288
download "$release_url/$base_loader" "$downloads/$base_loader" "$base_loader_sha"
download "$release_url/HARDENING-METADATA.txt" "$downloads/HARDENING-METADATA.txt" \
    af2dfcd008cf6a10a4fddd42c811174e78bdad5e0cf9ca7a48a83f7d18779fcc
download "https://codeload.github.com/u-boot/u-boot/tar.gz/$u_boot_commit" \
    "$archive" "$u_boot_archive_sha"

xz -dc -- "$downloads/$base_image.xz" > "$scratch/$base_image"
verify "$scratch/$base_image" "$base_image_sha"
loader_size=$(stat -c %s "$downloads/$base_loader")
cmp -n "$loader_size" --ignore-initial="0:$loader_offset" \
    "$downloads/$base_loader" "$scratch/$base_image"

tar -xzf "$archive" --strip-components=1 -C "$source_dir"
git -C "$source_dir" init --quiet
for patch in 0001-t95-axp313-h616-fel-bringup.patch 0002-t95-ac300-preinit-command.patch; do
    git -C "$source_dir" apply "$project/build/patches/$patch"
done
# Same version suffix, timestamp and boot environment as the published loader.
ub_make() {
    make -s -C "$source_dir" -j"${JOBS:-8}" CROSS_COMPILE=aarch64-linux-gnu- \
        LOCALVERSION=-dirty "$@"
}
ub_make t95_axp313_defconfig
bootcommand=$(strings -a "$downloads/$base_loader" | sed -n 's/^bootcmd=//p')
[[ "$bootcommand" == 'if t95_ac300;'*'/boot/boot.scr;'* ]] || die 'Bootkommando fehlt'
"$source_dir/scripts/config" --file "$source_dir/.config" --set-str BOOTCOMMAND "$bootcommand" \
    --set-str IDENT_STRING ' T95-AC300-EXT4BOOT-6.18-CANDIDATE'
ub_make olddefconfig
for option in ARM64=y MACH_SUN50I_H616=y SPL_IMAGE_TYPE_SUNXI_TOC0=y \
    SUNXI_DRAM_MAX_SIZE=0x100000000 ARCH_FIXUP_FDT_MEMORY=y ENV_IS_NOWHERE=y; do
    grep -Fxq "CONFIG_$option" "$source_dir/.config" || die "Konfiguration fehlt: $option"
done

printf 'Reproduziere den vollständigen v1.0.1-Loader ...\n'
ub_make tools u-boot-nodtb.bin u-boot.dtb
mkdir -p "$source_dir/spl"
head -c "$spl_size" "$downloads/$base_loader" > "$source_dir/spl/sunxi-spl.bin"
tail -c "+$((spl_size + 1))" "$downloads/$base_loader" > "$scratch/base.itb"
"$source_dir/tools/dumpimage" -T flat_dt -p 1 -o "$scratch/bl31.bin" "$scratch/base.itb" >/dev/null
verify "$scratch/bl31.bin" e0a2a15bcd198452a71587d0a20d0bc099fc00f5bd902210e778f41791a63bd0
# Run upstream binman with the signed first stage from the release.
cat > "$scratch/assemble.mk" <<'EOF'
.PHONY: t95-preview
t95-preview: tools u-boot-nodtb.bin u-boot.dtb
	$(call cmd,binman)
EOF
assemble() {
    ub_make -f Makefile -f "$scratch/assemble.mk" BL31="$scratch/bl31.bin" t95-preview
}
assemble
cmp "$downloads/$base_loader" "$loader" || die 'v1.0.1 nicht reproduzierbar. Toolchain prüfen.'

printf 'Kompiliere U-Boot mit der erweiterten RAM-Prüfung ...\n'
git -C "$source_dir" apply "$project/build/patches/0004-t95-h616-toc0-ram-probe.patch"
assemble
# This reference build differs only in the argument passed to get_ram_size().
verify "$loader" 07e6b02e0ec82fb4bd13a279476f41dd9fa2c1418e032804f12ca3cba40c6ec8
cmp -n "$spl_size" "$downloads/$base_loader" "$loader"
[[ $(stat -c %s "$loader") == "$loader_size" ]] || die 'Loadergröße geändert'
cp --reflink=auto "$scratch/$base_image" "$image"
dd if="$loader" of="$image" bs=8192 skip=$((spl_size / 8192)) seek=$((fit_offset / 8192)) \
    conv=notrunc,fsync status=none
cmp -n "$fit_offset" "$scratch/$base_image" "$image"
cmp -n "$loader_size" --ignore-initial="0:$loader_offset" "$loader" "$image"
cmp --ignore-initial="$((loader_offset + loader_size))" "$scratch/$base_image" "$image"

printf 'Prüfe Dateisystem und generischen Auslieferungszustand ...\n'
image_sha=$(sha "$image")
sed -e "s/^image_filename=.*/image_filename=$filename/" \
    -e "s/^image_sha256=.*/image_sha256=$image_sha/" \
    "$downloads/HARDENING-METADATA.txt" > "$audit/HARDENING-METADATA.txt"
(cd "$audit" && sha256sum -- "$filename" HARDENING-METADATA.txt > SHA256SUMS)
bash "$project/build/audit-t95-generic-release-image.sh" "$audit"
cp "$audit/HARDENING-METADATA.txt" "$result/"
printf 'Komprimiere und vergleiche mit dem geprüften Rohimage ...\n'
xz -T4 -6 --check=sha256 -c -- "$image" > "$result/$filename.xz"
xz -dc -- "$result/$filename.xz" | cmp - "$image"
cat > "$result/RELEASE-MANIFEST.txt" <<EOF
release_id=$release_id
channel=preview
base_release=v1.0.1
board=H616-T95MAX-AXP313A-V3.0
target=4 GB RAM
system=Armbian 26.8.4 Trixie
kernel_release=6.18.48-current-sunxi64
u_boot_commit=$u_boot_commit
u_boot_compiler=$(aarch64-linux-gnu-gcc -dumpfullversion)
dram_detection=automatic U-Boot fallback probe up to 4 GiB
image_compressed=$filename.xz
image_uncompressed=$filename
image_uncompressed_size=$(stat -c %s "$image")
image_uncompressed_sha256=$image_sha
loader_offset_bytes=$loader_offset
loader_sha256=$(sha "$loader")
spl_source=unchanged v1.0.1 TOC0
spl_sha256=$(sha "$source_dir/spl/sunxi-spl.bin")
rootfs=unchanged v1.0.1 ext4 at byte 4194304
image_state=generic_root_locked
personalization_tool=tools/provision-t95-release-image.sh
hardware_status=untested on the 4 GB variant
EOF
(cd "$result" && sha256sum -- "$filename.xz" HARDENING-METADATA.txt RELEASE-MANIFEST.txt > SHA256SUMS && sha256sum -c SHA256SUMS)
mkdir -p "$(dirname "$output")"
mv -T -- "$result" "$output"
printf 'Preview-Assets: %s\n' "$output"
