#!/usr/bin/env bash
# Find the T95 by comparing devices with its Ethernet connection off and on.
set -euo pipefail
export LC_ALL=C

language=de
if [[ ${1:-} == --english ]]; then
    language=en
    shift
fi

message() {
    if [[ $language == en ]]; then
        printf '%s\n' "$2"
    else
        printf '%s\n' "$1"
    fi
}

fail() {
    message "$1" "$2" >&2
    exit 1
}

prompt() {
    read -r -p "$(message "$1" "$2")" reply || exit 1
}

if (( $# > 0 )); then
    fail 'Aufruf: bash find-t95.sh [--english]' 'Usage: bash find-t95.sh [--english]'
fi
if [[ $(uname -s) != Linux || $(uname -r) == *[Mm]icrosoft* ]]; then
    fail 'Starte die Suche auf einem nativen Ubuntu-PC. Unter Windows nutze „Router öffnen“.' \
        'Run the finder on native Ubuntu. On Windows, use “Open the router”.'
fi
if ! command -v ip >/dev/null || ! command -v nmap >/dev/null; then
    fail 'Suchwerkzeug fehlt. Installiere es mit: sudo apt update && sudo apt install iproute2 nmap' \
        'A discovery tool is missing. To install the tools, run: sudo apt update && sudo apt install iproute2 nmap'
fi

routes=$(ip -4 -o route show default)
declare -a gateways=() interfaces=() networks=() sources=()
while read -r gateway interface; do
    [[ -n $gateway && -n $interface ]] || continue
    # Match the gateway against routes on this link, never against a routed target.
    linked_routes=$(ip -4 -o route show match "$gateway/32" dev "$interface" proto kernel scope link)
    while read -r network source; do
        # Limit the finder to directly connected IPv4 ranges of at most 4096 addresses.
        [[ $network =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}/(2[0-9]|3[01])$ && -n $source ]] || continue
        gateways+=("$gateway")
        interfaces+=("$interface")
        networks+=("$network")
        sources+=("$source")
    done < <(awk '{ for (i = 2; i < NF; i++) if ($i == "src") print $1, $(i + 1) }' <<< "$linked_routes")
done < <(awk '$1 == "default" && $2 == "via" && $4 == "dev" { print $3, $5 }' <<< "$routes" | sort -u)

if (( ${#networks[@]} == 0 )); then
    fail 'Kein direkt verbundenes IPv4-Heimnetz bis 4.096 Adressen gefunden. Verbinde den PC mit dem Heimnetz oder nutze die Router-Geräteliste.' \
        'No directly connected IPv4 home network of up to 4096 addresses was found. Connect the PC to the home network or use the router device list.'
fi

selected=0
if (( ${#networks[@]} > 1 )); then
    message 'Wähle die Verbindung zum Router, an dem die T95 angeschlossen ist.' \
        'Select the connection to the router the T95 is plugged into.'
    for index in "${!networks[@]}"; do
        interface=${interfaces[index]}
        case $interface in
            wl*) connection="$(message WLAN Wi-Fi) ($interface)" ;;
            en*|eth*) connection="LAN ($interface)" ;;
            *) connection=$interface ;;
        esac
        printf '  %d) %s – %s\n' "$((index + 1))" "$connection" "${networks[index]}"
    done
    prompt 'Nummer: ' 'Number: '
    if [[ ! $reply =~ ^[1-9][0-9]{0,3}$ ]] || (( reply > ${#networks[@]} )); then
        fail 'Ungültige Auswahl. Starte die Suche erneut.' 'Invalid selection. Run the finder again.'
    fi
    selected=$((reply - 1))
fi

gateway=${gateways[selected]}
interface=${interfaces[selected]}
network=${networks[selected]}
source=${sources[selected]}
printf '%s %s (%s)\n' "$(message 'Heimnetz:' 'Home network:')" "$interface" "$network"

scan() {
    local output addresses
    if ! output=$(sudo -- nmap -sn -n -PR --send-eth -e "$interface" -oG - "$network"); then
        fail 'Die Gerätesuche ist fehlgeschlagen. Prüfe die Verbindung oder nutze die Router-Geräteliste.' \
            'Device discovery failed. Check the connection or use the router device list.'
    fi
    addresses=$(awk -F '\t' '$1 ~ /^Host: / && $2 == "Status: Up" { split($1, host, " "); print host[2] }' <<< "$output")
    if ! grep -Fxq -- "$gateway" <<< "$addresses"; then
        fail 'Der Router antwortet bei der Suche nicht. Prüfe die Verbindung oder nutze die Router-Geräteliste.' \
            'The router did not respond to discovery. Check the connection or use the router device list.'
    fi
    awk -v gateway="$gateway" -v source="$source" 'NF && $0 != gateway && $0 != source' <<< "$addresses" | sort -u
}

# Each snapshot is a sorted list. Include only addresses that were absent
# when the cable was out and, when available, present before unplugging it.
find_candidates() {
    local disconnected=$1 previously_connected=$2 require_previous=$3
    local attempt connected found
    message 'Suche die T95. Der Start kann etwas dauern …' \
        'Looking for the T95. Startup may take a little while …' >&2
    for ((attempt = 0; attempt < 8; attempt++)); do
        if (( attempt > 0 )); then sleep 8; fi
        connected=$(scan) || return 1
        found=$(comm -13 <(printf '%s\n' "$disconnected") <(printf '%s\n' "$connected") | sed '/^$/d')
        if [[ $require_previous == yes && -n $found ]]; then
            found=$(comm -12 <(printf '%s\n' "$previously_connected") <(printf '%s\n' "$found"))
        fi
        if [[ -n $found ]]; then
            printf '%s\n' "$found"
            return
        fi
    done
    return 0
}

prompt 'Ist die T95 bereits eingeschaltet und per LAN verbunden? [J/n] ' \
    'Is the T95 already powered on and connected by Ethernet? [Y/n] '
case ${reply,,} in
    ''|j|ja|y|yes)
        message 'Erfasse die verbundenen Geräte …' 'Recording connected devices …'
        previously_connected=$(scan)
        prompt 'Ziehe nur das LAN-Kabel an der T95 ab. Lass den Strom angeschlossen. Drücke Enter. ' \
            'Unplug only the T95 Ethernet cable. Leave the power connected. Press Enter. '
        require_previous=yes
        ;;
    n|nein|no)
        previously_connected=''
        require_previous=no
        ;;
    *) fail 'Bitte antworte mit J oder N.' 'Please answer Y or N.' ;;
esac

message 'Erfasse die Geräte ohne die T95 …' 'Recording devices without the T95 …'
disconnected=$(scan)
prompt 'Verbinde das LAN-Kabel, schalte die T95 bei Bedarf ein und drücke Enter. ' \
    'Connect the Ethernet cable, switch on the T95 if needed, and press Enter. '
candidates=$(find_candidates "$disconnected" "$previously_connected" "$require_previous")

if [[ $candidates == *$'\n'* && $require_previous == no ]]; then
    message 'Mehrere Geräte sind dazugekommen. Vergleiche noch einmal nur das LAN-Kabel der T95.' \
        'Several devices appeared. Run another comparison using only the T95 Ethernet cable.'
    prompt 'Ziehe nur das LAN-Kabel an der T95 ab und drücke Enter. ' \
        'Unplug only the T95 Ethernet cable and press Enter. '
    disconnected=$(scan)
    prompt 'Stecke das LAN-Kabel wieder ein und drücke Enter. ' \
        'Reconnect the Ethernet cable and press Enter. '
    candidates=$(find_candidates "$disconnected" "$candidates" yes)
fi

if [[ -z $candidates ]]; then
    fail 'Keine T95-IP zugeordnet. Warte gegebenenfalls auf den Start, prüfe das LAN-Kabel oder öffne die Router-Geräteliste.' \
        'No T95 address identified. If needed, wait for startup, check Ethernet, or open the router device list.'
fi
if [[ $candidates == *$'\n'* ]]; then
    message 'Mehrere mögliche Adressen. Gleiche sie mit der Router-Geräteliste ab:' \
        'Multiple possible addresses. Compare them with the router device list:' >&2
    printf '%s\n' "$candidates" >&2
    exit 1
fi

printf '\n%s %s\n' "$(message 'Wahrscheinliche T95-IP:' 'Likely T95 IP:')" "$candidates"
message 'Prüfe die Zuordnung vor dem ersten SSH-Login (Schritt 4 der Installation).' \
    'Verify the device before the first SSH login (installation step 4).'
printf 'ssh root@%s\n' "$candidates"
