#!/usr/bin/env bash
# Keep the preview entry point separate, with the same English SD workflow.
set -euo pipefail
export LC_ALL=C
umask 077

readonly installer=install-t95-release.sh
readonly installer_sha=8fa7126027af1bf42031560346bcdde8703b6e0c696277a88f60b78cf8a7b26b
readonly repo=Web-Developer-DB/t95-tvbox-to-armbian-home-server
die() { printf 'Error: %s\n' "$*" >&2; exit 1; }

if [[ $# -ne 0 && ( $# -ne 2 || $1 != --local || ! -d $2 ) ]]; then
    die 'Usage: bash install-t95-4gib-preview.sh [--local ASSET_DIR]'
fi
launcher=
if [[ -f ${BASH_SOURCE[0]:-} ]]; then
    launcher="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$installer"
fi
if [[ ! -f "$launcher" ]]; then
    [[ $# -eq 0 ]] || die 'Offline mode requires all installer scripts in the same folder.'
    tmp=$(mktemp -d)
    trap 'rm -rf -- "$tmp"' EXIT
    launcher="$tmp/$installer"
    curl -fsSL --retry 3 -o "$launcher" \
        "https://raw.githubusercontent.com/$repo/v1.0.2/tools/$installer"
fi
[[ $(sha256sum < "$launcher" | awk '{print $1}') == "$installer_sha" ]] ||
    die 'Installer checksum failed. Download the matching preview scripts again.'
bash "$launcher" --preview "$@"
