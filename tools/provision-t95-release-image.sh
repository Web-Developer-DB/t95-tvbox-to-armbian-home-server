#!/usr/bin/env bash
# Personalize a regular image file only. Never publish this copy or its manifest.
# CHANGE-ID: HARDEN
# T95-CHANGE: set a private root password and configure manual regional settings.
set -euo pipefail
export LC_ALL=C
umask 077

generic_image=${1:-}
personal_image=${2:-}
manifest="$personal_image.t95-provisioned-manifest"
expected_confirmation='PROVISION-T95-ROOT-PASSWORD'
partition_offset=4194304
first_login_config="$(dirname "${BASH_SOURCE[0]}")/t95-first-login.sh"

die() { printf 'Error: %s\n' "$*" >&2; exit 1; }
[[ $# -eq 3 ]] || die "Usage: $0 GENERIC.img PERSONAL.img $expected_confirmation"
[[ "$3" == "$expected_confirmation" ]] || die 'Incorrect confirmation token.'
[[ -f "$generic_image" && ! -L "$generic_image" ]] || die 'The original image must be a regular file.'
for file in "$personal_image" "$manifest"; do
    [[ ! -e "$file" && ! -L "$file" ]] || die "File already exists. Choose a new name: $file"
done
for tool in awk bash chmod cmp cp dd debugfs e2fsck grep head mktemp openssl rm sha256sum stat sync; do
    command -v "$tool" >/dev/null || die "Missing tool: $tool"
done

[[ -s "$first_login_config" ]] || die 'Missing t95-first-login.sh next to the provisioning script.'
bash -n "$first_login_config" || die 'Invalid first-login configuration.'

image_size=$(stat -c %s "$generic_image")
[[ "$image_size" =~ ^[0-9]+$ && "$image_size" -gt "$partition_offset" && $((image_size % 4194304)) -eq 0 ]] \
    || die 'Unexpected T95 image size or alignment.'
[[ $(head -c 8 <(dd if="$generic_image" bs=1 skip=8192 count=8 status=none)) == TOC0.GLH ]] \
    || die 'The T95 TOC0 loader is missing.'
rootfs_blocks=$(((image_size - partition_offset) / 4194304))

if { : < /dev/tty; } 2>/dev/null; then
    prompt_input=/dev/tty
elif [[ -t 0 ]]; then
    prompt_input=/dev/stdin
else
    die 'Enter the password in an interactive terminal. Piped input is disabled.'
fi
printf 'Choose the initial root password for this private copy. Input is hidden.\n' >&2
IFS= read -r -s -p 'Root password: ' password < "$prompt_input"
printf '\n' >&2
IFS= read -r -s -p 'Repeat root password: ' password_confirm < "$prompt_input"
printf '\n' >&2
[[ -n "$password" ]] || die 'The password cannot be empty.'
[[ "$password" == "$password_confirm" ]] || die 'Passwords do not match.'
root_hash=$(printf '%s' "$password" | openssl passwd -6 -stdin)
unset password password_confirm
[[ "$root_hash" == \$6\$* ]] || die 'Could not generate the password hash.'

work=$(mktemp -d "${TMPDIR:-/tmp}/t95-provision.XXXXXX")
trap 'rm -rf -- "$work"' EXIT
rootfs="$work/rootfs.ext4"
dd if="$generic_image" of="$rootfs" bs=4M skip=1 count="$rootfs_blocks" conv=fsync status=none
e2fsck -fn "$rootfs" >/dev/null || die 'The original filesystem failed verification.'

# Armbian 26.8.4 sources its empty first-login marker AFTER defining the
# location function, then deletes the marker only after successful setup.
# Override just that function for this login. Answering "no" would still
# contact IP services and open the manual locale/time zone menus.
firstlogin=/usr/lib/armbian/armbian-firstlogin
marker=/root/.not_logged_in_yet
firstlogin_sha=20913d9ec5945d73d7748682bcd07c62b736ae2d1e723da3133883fc358e5f9f
[[ $(debugfs -R "cat $firstlogin" "$rootfs" 2>/dev/null | sha256sum | awk '{print $1}') == "$firstlogin_sha" ]] \
    || die 'Unsupported Armbian first-login script. Check the image version.'
marker_stat=$(debugfs -R "stat $marker" "$rootfs" 2>/dev/null)
[[ "$marker_stat" == *"Type: regular"* && "$marker_stat" =~ Size:[[:space:]]+0[[:space:]] ]] \
    || die 'Expected an empty Armbian first-login configuration.'
cp -- "$first_login_config" "$work/first-login"
chmod 0600 "$work/first-login"

debugfs -R 'cat /etc/shadow' "$rootfs" 2>/dev/null > "$work/shadow.before"
awk -F: '$1 == "root" { ok=($2 == "!"); exit } END { exit !ok }' "$work/shadow.before" \
    || die 'The original release image must have a locked root account.'
printf '%s' "$root_hash" > "$work/root-hash"
unset root_hash
awk -F: 'NR == FNR { hash=$0; next } BEGIN { OFS=":" } $1 == "root" { $2=hash } { print }' \
    "$work/root-hash" "$work/shadow.before" > "$work/shadow.personalized"

# Use fixed relative names inside debugfs, even if TMPDIR contains spaces.
# Some debugfs errors return success, so verify both content and permissions.
replace_private_file() (
    cd "$work"
    local src=$1 dest=$2 info
    debugfs -w -R "rm $dest" rootfs.ext4 >/dev/null 2>&1
    debugfs -w -R "write $src $dest" rootfs.ext4 >/dev/null 2>&1
    debugfs -R "cat $dest" rootfs.ext4 2>/dev/null | cmp - "$src" || die "Read-back failed for $dest."
    info=$(debugfs -R "stat $dest" rootfs.ext4 2>/dev/null)
    [[ "$info" =~ Mode:[[:space:]]+0600 && "$info" =~ User:[[:space:]]+0[[:space:]]+Group:[[:space:]]+0[[:space:]] ]] \
        || die "Incorrect permissions on $dest."
)
replace_private_file first-login "$marker"
replace_private_file shadow.personalized /etc/shadow
e2fsck -fn "$rootfs" >/dev/null || die 'The personalized filesystem failed verification.'

cp --reflink=auto "$generic_image" "$personal_image"
chmod 0600 "$personal_image"
dd if="$rootfs" of="$personal_image" bs=4M seek=1 count="$rootfs_blocks" conv=notrunc,fsync status=none
cmp "$rootfs" <(dd if="$personal_image" bs=4M skip=1 count="$rootfs_blocks" status=none) \
    || die 'The personalized filesystem failed read-back verification.'
personal_sha=$(sha256sum "$personal_image" | awk '{print $1}')
generic_sha=$(sha256sum "$generic_image" | awk '{print $1}')
{
    printf '%s\n' 'format=T95-PROVISIONED-IMAGE-1'
    printf 'generic_image_sha256=%s\n' "$generic_sha"
    printf 'personalized_image_filename=%s\n' "$(basename "$personal_image")"
    printf 'personalized_image_size=%s\n' "$image_size"
    printf 'personalized_image_sha256=%s\n' "$personal_sha"
    printf '%s\n' 'first_login=manual-region-v1'
    printf '%s\n' 'root_password_hash=excluded'
    printf '%s\n' 'ssh_host_keys=generated_on_target_before_ssh_service'
    printf '%s\n' 'purpose=local_only_not_a_public_release_asset'
} > "$manifest"
chmod 0600 "$manifest"
sync
printf 'Private image created and verified.\n'
printf 'Image: %s\nManifest: %s\n' "$personal_image" "$manifest"
printf 'Keep both files private. Do not upload them or commit them to Git.\n'
