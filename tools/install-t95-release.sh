#!/usr/bin/env bash
# Prepare the stable or preview SD on a Linux PC. Only the SD writer needs sudo.
set -euo pipefail
export LC_ALL=C
umask 077

readonly repo=Web-Developer-DB/t95-tvbox-to-armbian-home-server
readonly provision=provision-t95-release-image.sh
readonly first_login=t95-first-login.sh
readonly writer=write-t95-provisioned-image-to-sd.sh
die() { printf 'Error: %s\n' "$*" >&2; exit 1; }
matches() {
    [[ -f "$1" && ! -L "$1" && $(sha256sum < "$1" | awk '{print $1}') == "$2" ]]
}

# The v1.0.2 archive and the hardware-tested preview are byte-identical.
# The historical entry point keeps its own filenames and working directory.
readonly tools_ref=v1.0.2
readonly archive_sha=f46e0913f95f0c177a4a6f4f6009dd1cf78a5857dd45f53b57cb2baafcac2914
readonly image_sha=d755d622c180c05e9cedbe6f98d16e47f6787bbb9eab8f69d46be80255545570
if [[ ${1:-} == --preview ]]; then
    shift
    version=v1.0.2-4gib-preview.1
    work="$HOME/t95-4gb-preview/$version"
    private="$work"
    printf 'T95 Max | 4 GB RAM preview | %s\n' "$version"
    printf 'Experimental. Keep your working card and use a spare microSD.\n'
else
    version=v1.0.2
    work="${T95_WORKDIR:-$HOME/t95-install/$version}"
    private="$work/t95-private"
    printf 'T95 Max | H616-T95MAX-AXP313A-V3.0 | 2 GB / 4 GB RAM | %s\n' "$version"
fi
if [[ $# -eq 1 && $1 == --version ]]; then exit 0; fi
readonly name="T95-H616-AXP313A-Armbian-26.8.4-6.18.48-$version.img"

local_assets=
if [[ $# -eq 2 && $1 == --local && -d $2 ]]; then
    local_assets=$(cd "$2" && pwd)
elif [[ $# -ne 0 ]]; then
    die 'Usage: bash install-t95-release.sh [--preview] [--local ASSET_DIR | --version]'
fi

[[ -t 0 ]] || die 'Run in an interactive terminal.'
(( EUID != 0 )) || die 'Run as a regular user without sudo.'
for tool in awk bash chmod cmp cp dd debugfs e2fsck findmnt grep head lsblk mktemp mv openssl \
            partprobe sed sha256sum stat sudo sync udevadm umount xz; do
    command -v "$tool" >/dev/null || die "Missing tool: $tool"
done

mkdir -p -- "$private"
tmp=$(mktemp -d "$work/.prepare.XXXXXX")
trap 'rm -rf -- "$tmp"' EXIT

# Use adjacent helpers in a checkout, embedded copies in the release asset,
# or checksum-pinned copies from the release tag for a standalone source file.
tools=
if [[ -f ${BASH_SOURCE[0]:-} ]]; then
    dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
    if [[ -f "$dir/$provision" && -f "$dir/$writer" && -f "$dir/$first_login" ]]; then tools=$dir; fi
fi
# T95_EMBED_HELPERS
if [[ -n "$local_assets" ]]; then
    [[ -n "$tools" ]] || die 'Offline mode requires the bundled installer or a complete checkout.'
else
    command -v curl >/dev/null || die 'Missing tool: curl'
fi

helper() {
    local file=$1 digest=$2
    if [[ -n "$tools" ]]; then
        cp -- "$tools/$file" "$tmp/$file"
    else
        curl -fsSL --retry 3 -o "$tmp/$file" \
            "https://raw.githubusercontent.com/$repo/$tools_ref/tools/$file"
    fi
    matches "$tmp/$file" "$digest" || die "Checksum failed for $file. Download the matching installer and tools again."
}
helper "$provision" a296b9304979aa99ba3a89baadc5ce7a18a90a9d55b6b298bc83feb45e2707f0
helper "$first_login" 9b65afd2febe335988b626628776fb776bff978aecd7c82efc561aed6d75a8da
helper "$writer" b47ff645be1f5477b324a5cbf812e4df2b0e3f26b75e4393b9bc51101f6cc6ba

archive="$work/$name.xz"
if [[ -n "$local_assets" ]]; then
    archive="$local_assets/$name.xz"
    matches "$archive" "$archive_sha" || die "Missing or invalid file: $archive"
elif ! matches "$archive" "$archive_sha"; then
    printf 'Downloading %s ...\n' "$version"
    curl -fL --retry 3 -o "$tmp/$name.xz" \
        "https://github.com/$repo/releases/download/$version/$name.xz" ||
        die "Could not download $version."
    matches "$tmp/$name.xz" "$archive_sha" || die 'The downloaded image failed verification.'
    if [[ -e "$archive" || -L "$archive" ]]; then
        backup=$(mktemp -d "$work/invalid.XXXXXX")
        mv -T -- "$archive" "$backup/$name.xz"
        printf 'Saved the previous download in %s.\n' "$backup"
    fi
    mv -T -- "$tmp/$name.xz" "$archive"
fi
printf 'Verified %s.xz\n' "$name"

# Keep old copies intact. Only offer reuse for this release, setup and hash.
personal="$private/t95-personal.img"
manifest="$personal.t95-provisioned-manifest"
if [[ -e "$personal" || -e "$manifest" ]] && ! grep -Fxq 'first_login=manual-region-v1' "$manifest" 2>/dev/null; then
    printf 'Keeping the older copy separate because it lacks manual regional setup.\n'
    personal="$private/t95-personal-manual.img"
    manifest="$personal.t95-provisioned-manifest"
fi
reuse=no
if [[ -f "$manifest" && ! -L "$manifest" ]] &&
   grep -Fxq 'first_login=manual-region-v1' "$manifest" &&
   grep -Fxq "generic_image_sha256=$image_sha" "$manifest" &&
   matches "$personal" "$(sed -n 's/^personalized_image_sha256=//p' "$manifest")"; then
    read -r -p 'Reuse your private copy with its existing password? [Y/n] ' answer
    case "${answer,,}" in
        ''|y|yes) reuse=yes ;;
        n|no) ;;
        *) die 'Cancelled.' ;;
    esac
fi
if [[ "$reuse" == no ]]; then
    printf 'Extracting and verifying the image ...\n'
    xz -dc -- "$archive" > "$tmp/$name"
    matches "$tmp/$name" "$image_sha" || die 'The extracted image failed verification.'
    if [[ -e "$personal" || -L "$personal" || -e "$manifest" || -L "$manifest" ]]; then
        personal="$(mktemp -d "$private/private.XXXXXX")/t95-personal.img"
        manifest="$personal.t95-provisioned-manifest"
    fi
    bash "$tmp/$provision" "$tmp/$name" "$personal" PROVISION-T95-ROOT-PASSWORD
fi
printf 'Private copy: %s\n' "$personal"
printf 'At first login, select your country, time zone and language manually.\n'

printf 'Writing will erase the entire selected USB drive.\n'
read -r -p 'Write the microSD now? [y/N] ' answer
case "${answer,,}" in
    y|yes) ;;
    *) printf 'Preparation complete. No card written.\n'; exit 0 ;;
esac

mapfile -t disks < <(lsblk -dnpo PATH,TRAN,RM,TYPE |
    awk '$1 ~ /^\/dev\/sd[a-z]+$/ && $2 == "usb" && $3 == 1 && $4 == "disk" {print $1}')
(( ${#disks[@]} )) || die 'No removable USB disk found. Connect a USB card reader and try again.'
lsblk -dn -o PATH,SIZE,MODEL,SERIAL,TRAN,RM,TYPE "${disks[@]}"
printf 'Check the size, model and serial number. All data on the selected disk will be lost.\n'
read -r -p 'Type the exact device path to erase it (Enter cancels): ' target
for disk in "${disks[@]}"; do
    if [[ "$target" == "$disk" ]]; then
        bash "$tmp/$writer" "$target" "$personal" "$manifest" WRITE-T95-PROVISIONED-TO-SDX
        exit 0
    fi
done
die 'No matching target confirmed. No card written.'
