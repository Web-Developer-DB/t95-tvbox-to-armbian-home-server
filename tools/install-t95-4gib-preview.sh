#!/usr/bin/env bash
# Install the 4 GB preview on a spare USB microSD. Run on a Linux PC as a
# normal user. Only the existing SD writer may request elevated privileges.
set -euo pipefail
umask 077

readonly version=v1.0.2-4gib-preview.1
readonly repo=Web-Developer-DB/t95-tvbox-to-armbian-home-server
readonly name="T95-H616-AXP313A-Armbian-26.8.4-6.18.48-$version.img"
readonly archive_sha=f46e0913f95f0c177a4a6f4f6009dd1cf78a5857dd45f53b57cb2baafcac2914
readonly image_sha=d755d622c180c05e9cedbe6f98d16e47f6787bbb9eab8f69d46be80255545570
readonly provision=provision-t95-release-image.sh
readonly writer=write-t95-provisioned-image-to-sd.sh
readonly work="$HOME/t95-4gb-preview/$version"

msg() {
    case "${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}" in
        de*) printf '%s\n' "$2" ;;
        *)   printf '%s\n' "$1" ;;
    esac
}
die() { msg "$@" >&2; exit 1; }
matches() {
    [[ -f "$1" && ! -L "$1" && $(sha256sum -- "$1" | awk '{print $1}') == "$2" ]]
}

local_assets=
if [[ $# -eq 2 && $1 == --local && -d $2 ]]; then
    local_assets=$(cd "$2" && pwd)
    tools=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
elif [[ $# -ne 0 ]]; then
    die 'Usage: bash install-t95-4gib-preview.sh [--local ASSET_DIR]' \
        'Aufruf: bash install-t95-4gib-preview.sh [--local RELEASE_ORDNER]'
fi

printf '\nT95 Max · 4 GB RAM · %s · H616-T95MAX-AXP313A-V3.0\n' "$version"
msg 'Experimental. Keep your working card and use a spare microSD.' \
    'Experimentell. Bewahre deine funktionierende Karte auf und verwende eine separate microSD.'
[[ -t 0 ]] || die 'Run in an interactive terminal.' 'Bitte in einem interaktiven Terminal starten.'
(( EUID != 0 )) || die 'Run without sudo.' 'Bitte ohne sudo starten.'
if [[ -z "$local_assets" ]]; then
    command -v curl >/dev/null || die 'Missing tool: curl' 'Werkzeug fehlt: curl'
fi
for tool in awk bash cp dd debugfs e2fsck findmnt grep head lsblk mktemp mv openssl partprobe \
            sed sha256sum stat sudo sync udevadm umount xz; do
    command -v "$tool" >/dev/null || die "Missing tool: $tool" "Werkzeug fehlt: $tool"
done

mkdir -p "$work"
tmp=$(mktemp -d "$work/.prepare.XXXXXX")
trap 'rm -rf -- "$tmp"' EXIT

# Fetch the helper scripts from the same tag as the installer. In local
# mode check the adjacent scripts against exactly the same digests.
helper() {
    local file=$1 digest=$2
    if [[ -n "$local_assets" ]]; then
        cp -- "$tools/$file" "$tmp/$file"
    else
        curl -fsSL --retry 3 -o "$tmp/$file" \
            "https://raw.githubusercontent.com/$repo/$version/tools/$file"
    fi
    matches "$tmp/$file" "$digest" || die "Checksum failed: $file" "Prüfsumme falsch: $file"
}
helper "$provision" a32cd53bdfe8c66bd8a5fcf7240191d3576317af2926c12e57a0eba31e06049b
helper "$writer" bee76283e1d81067fc6aea4f2a35224d0ae79e5abe315129bd7165531cfa3c4b

archive="$work/$name.xz"
if [[ -n "$local_assets" ]]; then
    archive="$local_assets/$name.xz"
elif ! matches "$archive" "$archive_sha"; then
    msg 'Downloading the 4 GB preview ...' 'Lade die 4-GB-Preview ...'
    curl -fL --retry 3 -o "$tmp/$name.xz" \
        "https://github.com/$repo/releases/download/$version/$name.xz" ||
        die "Could not download $version. Check that the preview has been published." \
            "Download von $version fehlgeschlagen. Prüfe, ob die Preview veröffentlicht wurde."
    matches "$tmp/$name.xz" "$archive_sha" || die 'Invalid download.' 'Download fehlerhaft.'
    mv -T -- "$tmp/$name.xz" "$archive"
fi
matches "$archive" "$archive_sha" || die "Missing or invalid file: $archive" "Datei fehlt oder ist fehlerhaft: $archive"

# Only reuse a private copy if it belongs to this exact preview and the
# personalization manifest still matches its contents.
personal="$work/t95-personal.img"
manifest="$personal.t95-provisioned-manifest"
reuse=no
if [[ -f "$manifest" && ! -L "$manifest" ]] &&
   grep -Fxq "generic_image_sha256=$image_sha" "$manifest" &&
   matches "$personal" "$(sed -n 's/^personalized_image_sha256=//p' "$manifest")"; then
    read -r -p "$(msg 'Reuse your private copy with its existing password? [Y/n] ' \
        'Persönliche Kopie mit bisherigem Passwort verwenden? [J/n] ')" answer
    case "$answer" in
        ''|y|Y|yes|j|J|ja) reuse=yes ;;
        n|N|no|nein) ;;
        *) die 'Cancelled.' 'Abgebrochen.' ;;
    esac
fi
if [[ "$reuse" == no ]]; then
    msg 'Extracting and verifying the image ...' 'Entpacke und prüfe das Image ...'
    xz -dc -- "$archive" > "$tmp/$name"
    matches "$tmp/$name" "$image_sha" || die 'Invalid raw image.' 'Entpacktes Image fehlerhaft.'
    if [[ -e "$personal" || -L "$personal" || -e "$manifest" || -L "$manifest" ]]; then
        personal="$(mktemp -d "$work/private.XXXXXX")/t95-personal.img"
        manifest="$personal.t95-provisioned-manifest"
    fi
    msg 'Enter your new root password twice. The password prompts are in German. Input is hidden.' \
        'Gib das neue Root-Passwort zweimal ein. Die Eingabe bleibt unsichtbar.'
    bash "$tmp/$provision" "$tmp/$name" "$personal" PROVISION-T95-ROOT-PASSWORD
fi
msg "Keep this copy private: $personal" "Diese Kopie privat aufbewahren: $personal"

msg 'Writing will erase the entire selected USB drive.' 'Schreiben löscht den gesamten ausgewählten USB-Datenträger.'
read -r -p "$(msg 'Write the spare microSD now? [y/N] ' 'Separate microSD jetzt schreiben? [j/N] ')" answer
case "$answer" in
    y|Y|yes|j|J|ja) ;;
    *) msg 'Prepared only. No card written.' 'Vorbereitung beendet. Keine Karte beschrieben.'; exit 0 ;;
esac

mapfile -t disks < <(lsblk -dnpo PATH,TRAN,RM,TYPE |
    awk '$1 ~ /^\/dev\/sd[a-z]+$/ && $2 == "usb" && $3 == 1 && $4 == "disk" {print $1}')
(( ${#disks[@]} )) || die 'No removable USB disk found.' 'Kein wechselbarer USB-Datenträger gefunden.'
lsblk -dn -o PATH,SIZE,MODEL,SERIAL,TRAN,RM,TYPE "${disks[@]}"
msg 'Check the size, model and serial number. All data on the selected disk will be lost.' \
    'Größe, Modell und Seriennummer prüfen. Alle Daten auf dem gewählten Laufwerk gehen verloren.'
read -r -p "$(msg 'Type the exact device path to erase it (Enter cancels): ' \
    'Zum Löschen den genauen Gerätepfad eingeben (Enter bricht ab): ')" target
for disk in "${disks[@]}"; do
    if [[ "$target" == "$disk" ]]; then
        bash "$tmp/$writer" "$target" "$personal" "$manifest" WRITE-T95-PROVISIONED-TO-SDX
        msg 'Card verified. Power off the box before inserting it.' \
            'Karte geprüft. Vor dem Einsetzen die Box ausschalten.'
        exit 0
    fi
done
die 'No matching target confirmed. No card written.' 'Kein Ziel bestätigt. Keine Karte beschrieben.'
