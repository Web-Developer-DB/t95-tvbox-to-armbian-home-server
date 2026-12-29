#!/usr/bin/env bash
# Write one locally provisioned T95 image to a removable USB SD card. The
# selected card is the only block device opened; T95 eMMC and FEL are excluded.
# CHANGE-ID: RELEASE HARDEN
# T95-CHANGE: accept only a locally personalized, manifest-matched image.
# PORTING-NOTE: replace /dev/sdX with the current removable SD device.
set -euo pipefail
export LC_ALL=C
umask 022

device=${1:-}
image=${2:-}
manifest=${3:-}
confirmation=${4:-}
expected_confirmation='WRITE-T95-PROVISIONED-TO-SDX'

die() { printf 'Error: %s\n' "$*" >&2; exit 1; }
[[ $# -eq 4 ]] || die "Usage: $0 /dev/sdX PERSONAL.img MANIFEST $expected_confirmation"
[[ "$device" =~ ^/dev/sd[a-z]+$ && -b "$device" ]] || die 'Enter the path to a whole disk such as /dev/sdb.'
[[ -f "$image" && ! -b "$image" && ! -L "$image" ]] || die 'The private image must be a regular file.'
[[ -f "$manifest" && ! -b "$manifest" && ! -L "$manifest" ]] || die 'Missing private image manifest.'
[[ "$confirmation" == "$expected_confirmation" ]] || die 'Incorrect confirmation token.'
for tool in awk dd e2fsck findmnt grep head lsblk partprobe sed sha256sum stat sudo sync udevadm umount; do
    command -v "$tool" >/dev/null || die "Missing tool: $tool"
done

field() { sed -n "s/^$1=//p" "$manifest"; }
[[ $(field format) == T95-PROVISIONED-IMAGE-1 ]] || die 'Unknown private image manifest format.'
[[ $(field first_login) == manual-region-v1 ]] || die 'This copy lacks manual regional setup. Run the installer again.'
expected_name=$(field personalized_image_filename)
expected_size=$(field personalized_image_size)
expected_sha=$(field personalized_image_sha256)
[[ "$expected_name" == "$(basename "$image")" && "$expected_size" =~ ^[0-9]+$ && "$expected_sha" =~ ^[0-9a-f]{64}$ ]] \
    || die 'The private image does not match the manifest.'
[[ $(field root_password_hash) == excluded && $(field purpose) == local_only_not_a_public_release_asset ]] \
    || die 'The manifest does not identify a private installation image.'
actual_size=$(stat -c %s "$image")
actual_sha=$(sha256sum "$image" | awk '{print $1}')
[[ "$actual_size" == "$expected_size" && "$actual_sha" == "$expected_sha" ]] || die 'The private image has changed since preparation.'
[[ $((actual_size % 4194304)) -eq 0 && $(head -c 8 <(dd if="$image" bs=1 skip=8192 count=8 status=none)) == TOC0.GLH ]] \
    || die 'Invalid T95 TOC0 image.'

size=$(lsblk -dnbo SIZE "$device")
transport=$(lsblk -dno TRAN "$device" | sed 's/[[:space:]]*$//')
removable=$(lsblk -dno RM "$device" | sed 's/[[:space:]]*$//')
kind=$(lsblk -dno TYPE "$device" | sed 's/[[:space:]]*$//')
[[ "$size" =~ ^[0-9]+$ && "$size" -gt "$actual_size" ]] || die 'The target is too small for this image.'
[[ "$transport" == usb && "$removable" == 1 && "$kind" == disk ]] || die 'The target must be a removable USB disk.'
while IFS= read -r partition; do
    [[ "$partition" == "$device" ]] && continue
    if findmnt -rn -S "$partition" -o TARGET | grep -Fxq /; then
        die 'The selected disk contains the running system.'
    fi
done < <(lsblk -nrpo NAME "$device")

printf '%s\n' 'Safety checks passed.'
printf '  Image:       %s\n  Target:      %s (%s bytes, removable USB disk)\n' "$(basename "$image")" "$device" "$size"
printf '  WARNING: All data on %s will be erased.\n' "$device"
printf '  The internal T95 eMMC and Android storage will remain unchanged.\n'
sudo -p 'Enter the Linux PC password for %p: ' -v
while IFS= read -r partition; do
    [[ "$partition" == "$device" ]] && continue
    if findmnt -rn -S "$partition" >/dev/null; then
        printf 'Unmounting %s.\n' "$partition"
        sudo umount "$partition"
    fi
done < <(lsblk -nrpo NAME "$device")

printf 'Writing the verified private image to %s.\n' "$device"
dd if="$image" | sudo dd of="$device" bs=4M conv=fsync status=progress
sync
sudo partprobe "$device"
sudo udevadm settle
blocks=$((actual_size / 4194304))
readback_sha=$(sudo dd if="$device" bs=4M count="$blocks" status=none | sha256sum | awk '{print $1}')
[[ "$readback_sha" == "$actual_sha" ]] || die 'The SD card failed the read-back checksum test.'
[[ $(sudo dd if="$device" bs=1 skip=8192 count=8 status=none) == TOC0.GLH ]] || die 'The TOC0 header is missing from the SD card.'
sudo e2fsck -fn "${device}1" >/dev/null || die 'The ext4 filesystem on the card failed verification.'
printf '\nSD card written, read back and verified.\n'
printf 'Power off the T95 before inserting or removing the card.\n'
