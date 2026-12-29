#!/usr/bin/env bash
# Promote the tested preview, preserving both the raw image and its XZ stream.
# The seven files in the result directory are the complete public upload set.
set -euo pipefail
export LC_ALL=C
umask 077

project=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
version=v1.0.2
preview=v1.0.2-4gib-preview.1
prefix=T95-H616-AXP313A-Armbian-26.8.4-6.18.48
image=$prefix-$version.img
installer=install-t95-$version.sh
loader=T95-H616-AXP313A-u-boot-sunxi-with-spl.bin
dtb=T95-H616-AXP313A-tanix-6.18.dtb
repo=Web-Developer-DB/t95-tvbox-to-armbian-home-server
assets=${T95_ASSETS_DIR:-$project/release-assets}
output="$assets/$version"
archive_sha=f46e0913f95f0c177a4a6f4f6009dd1cf78a5857dd45f53b57cb2baafcac2914
raw_sha=d755d622c180c05e9cedbe6f98d16e47f6787bbb9eab8f69d46be80255545570
loader_sha=07e6b02e0ec82fb4bd13a279476f41dd9fa2c1418e032804f12ca3cba40c6ec8
dtb_sha=b4b0b19d8287663f79efc59e50fc0a7408f7a5a0900d2cc162bfb8a72834857e
spl_sha=60c659551170be0b93a1951ee94f2dd0987473f65135e926bd17181f64b6c9d2
die() { printf 'Error: %s\n' "$*" >&2; exit 1; }
sha() { sha256sum < "$1" | cut -d ' ' -f1; }
verify() { [[ $(sha "$1") == "$2" ]] || die "Unexpected SHA-256 for $1"; }

[[ ! -e "$output" && ! -L "$output" ]] || die "Output already exists: $output"
mkdir -p "$assets"
work=$(mktemp -d "$assets/.package.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
out="$work/release"
audit="$work/audit"
mkdir "$out" "$audit"

# Trust only the specific public inputs, never a private or provisioned image.
preview_file() {
    local src="$project/release-assets/$preview/$1"
    if [[ -f "$src" && ! -L "$src" ]]; then
        cp --reflink=auto "$src" "$2"
    else
        curl -fL --retry 3 "https://github.com/$repo/releases/download/$preview/$1" -o "$2"
    fi
    verify "$2" "$3"
}
preview_file "$prefix-$preview.img.xz" "$out/$image.xz" "$archive_sha"
preview_file HARDENING-METADATA.txt "$work/metadata" 535f6e20293c97f3e427a56b51c3ba22cbf6ab4e7a4e944dd46c60f6aa8d2e3f
xz -dc -- "$out/$image.xz" > "$audit/$image"
verify "$audit/$image" "$raw_sha"
sed "s/^image_filename=.*/image_filename=$image/" "$work/metadata" > "$audit/HARDENING-METADATA.txt"
(cd "$audit" && sha256sum "$image" HARDENING-METADATA.txt > SHA256SUMS)
bash "$project/build/audit-t95-generic-release-image.sh" "$audit"
cp "$audit/HARDENING-METADATA.txt" "$out/"

# Extract both companion binaries from this exact image. The v1.0.1 loader
# has the same size and a different RAM probe, so never copy it by filename.
dd if="$audit/$image" of="$out/$loader" bs=8192 skip=1 count=746905 iflag=count_bytes,fullblock status=none
verify "$out/$loader" "$loader_sha"
head -c 40960 "$out/$loader" > "$work/spl"
verify "$work/spl" "$spl_sha"
dd if="$audit/$image" of="$work/root.ext4" bs=4M skip=1 status=none
dtb_path=/boot/dtb-6.18.48-current-sunxi64/allwinner/sun50i-h616-t95-axp313-tanix-6.18.dtb
debugfs -R "cat $dtb_path" "$work/root.ext4" 2>/dev/null > "$out/$dtb"
verify "$out/$dtb" "$dtb_sha"

# Bundle the original helpers as quoted here-documents. At runtime the
# launcher still verifies their digests before running any of them.
launcher="$project/tools/install-t95-release.sh"
[[ $(grep -c '^# T95_EMBED_HELPERS$' "$launcher") == 1 ]] || die 'Missing bundling marker.'
for pin in "readonly tools_ref=$version" "readonly image_sha=$raw_sha" "readonly archive_sha=$archive_sha"; do
    grep -Fxq "$pin" "$launcher" || die "Launcher missing $pin"
done
{
    sed '/^# T95_EMBED_HELPERS$/,$d' "$launcher"
    cat <<'BUNDLE'
tools="$tmp/bundled"
mkdir "$tools"
BUNDLE
    for name in provision-t95-release-image.sh t95-first-login.sh write-t95-provisioned-image-to-sd.sh; do
        file="$project/tools/$name"
        bash -n "$file"
        grep -Fq "$(sha "$file")" "$launcher" || die "Update the pinned checksum for $name"
        printf "cat > \"\$tools/%s\" <<'T95_BUNDLED_HELPER'\n" "$name"
        cat "$file"
        printf '%s\n' T95_BUNDLED_HELPER
    done
    sed '1,/^# T95_EMBED_HELPERS$/d' "$launcher"
} > "$out/$installer"
chmod 0755 "$out/$installer"
bash -n "$out/$installer"
bash "$out/$installer" --version | grep -Fq " | $version" || die 'Incorrect installer version.'

cat > "$out/RELEASE-MANIFEST.txt" <<EOF
release_id=$version
channel=stable
board=H616-T95MAX-AXP313A-V3.0
target=2 GB and 4 GB RAM
system=Armbian 26.8.4 Trixie
kernel_release=6.18.48-current-sunxi64
image_source=$preview
image_compressed=$image.xz
image_compressed_size=$(stat -c %s "$out/$image.xz")
image_compressed_sha256=$archive_sha
image_uncompressed=$image
image_uncompressed_size=$(stat -c %s "$audit/$image")
image_uncompressed_sha256=$raw_sha
image_state=generic_root_locked
installer=$installer
installer_sha256=$(sha "$out/$installer")
personalization_tool=tools/provision-t95-release-image.sh
first_login=manual-region-v1
ssh_host_keys=absent_from_image
ssh_hostkey_generation=before_ssh_service
loader_filename=$loader
loader_offset_bytes=8192
loader_size=746905
loader_header=TOC0.GLH
loader_sha256=$loader_sha
spl_source=unchanged signed v1.0.1 TOC0
spl_sha256=$spl_sha
u_boot_commit=25049ad560826f7dc1c4740883b0016014a59789
u_boot_compiler=15.2.0
dram_detection=automatic U-Boot fallback probe up to 4 GiB
dtb_filename=$dtb
dtb_sha256=$dtb_sha
dram_voltage_uV=1360000
rootfs=unchanged v1.0.1 ext4 at byte 4194304
boot_diagnostic_args=clk_ignore_unused nohz=off
hardware_2gb=preview image, revised manual first login and reboot tested
hardware_4gb=preview image, 3.8 GiB visible, cold boot, Ethernet, SSH and memtester 3700M 3 reported in issue 1
hardware_report=https://github.com/$repo/issues/1#issuecomment-8164589784
emmc_access=none during microSD preparation
samba=optional post-install module
EOF
(
    cd "$out"
    sha256sum "$image.xz" "$installer" HARDENING-METADATA.txt RELEASE-MANIFEST.txt "$loader" "$dtb" > SHA256SUMS
    sha256sum -c SHA256SUMS
)
mv -T -- "$out" "$output"
printf 'Release ready in %s\n' "$output"
