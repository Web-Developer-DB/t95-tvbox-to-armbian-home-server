#!/usr/bin/env bash
# Sourced by Armbian 26.8.4 via /root/.not_logged_in_yet after it defines
# set_timezone_and_locales. No commands run until the new account exists.
# Armbian supplies atomic_write and removes this file on successful setup.

t95_choose_locale() {
    local zone=$1 country choice PS3='Language and region (number): '
    local -a choices
    # zone.tab uses one country code per line. Offer matching locales first,
    # including on systems with just one match. Never select one implicitly.
    country=$(awk -v zone="$zone" '$3 == zone {print $1; exit}' /usr/share/zoneinfo/zone.tab)
    mapfile -t choices < <(awk -v code="$country" '
        $2 == "UTF-8" && $1 != "en_US.UTF-8" && code != "" &&
        $1 ~ ("_" code "([.@]|$)") {print $1}
    ' /usr/share/i18n/SUPPORTED)
    choices+=('en_US.UTF-8' 'Other languages and regions')
    printf '\nChoose a language and region for this system.\n' >&2
    select choice in "${choices[@]}"; do
        case "$choice" in
            '') printf 'Enter a number from the list.\n' >&2 ;;
            'Other languages and regions')
                mapfile -t choices < <(awk '$2 == "UTF-8" {print $1}' /usr/share/i18n/SUPPORTED)
                select choice in "${choices[@]}"; do
                    [[ -n "$choice" ]] && { printf '%s\n' "$choice"; return 0; }
                    printf 'Enter a number from the list.\n' >&2
                done
                return 1 ;;
            *) printf '%s\n' "$choice"; return 0 ;;
        esac
    done
    return 1
}

t95_apply_locale() {
    local lang=$1
    # Enable only the exact UTF-8 entry and keep already generated locales.
    awk -v entry="$lang UTF-8" '
        $0 == "# " entry { $0=entry }
        $0 == entry { found=1 }
        { print }
        END { exit !found }
    ' /etc/locale.gen > /etc/locale.gen.tmp || return 1
    atomic_write /etc/locale.gen.tmp /etc/locale.gen || return 1
    timeout -k 5s 180s locale-gen --keep-existing || return 1
    # Debian trixie uses a symlink from /etc/default/locale to locale.conf.
    update-locale --reset --locale-file /etc/locale.conf.tmp \
        LANG="$lang" LANGUAGE="$lang" LC_MESSAGES="$lang" || return 1
    atomic_write /etc/locale.conf.tmp /etc/locale.conf
}

set_timezone_and_locales() {
    local zone lang
    local -x LC_ALL=C.UTF-8
    printf '\nChoose your time zone manually. Use the number next to each option.\n'
    # Use the local country-specific zone table. No network lookup or preset.
    while :; do
        zone=$(tzselect -t zone) || return 1
        [[ "$zone" =~ ^[[:alnum:]_+-]+(/[[:alnum:]_+-]+)*$ && -f "/usr/share/zoneinfo/$zone" ]] && break
        printf 'Choose a listed time zone, for example Europe/Berlin or UTC.\n' >&2
    done
    lang=$(t95_choose_locale "$zone") || return 1
    printf 'Setting time zone to %s ...\n' "$zone"
    if timeout -k 5s 30s timedatectl set-timezone "$zone" &&
       printf '%s\n' "$zone" > /etc/timezone.tmp &&
       atomic_write /etc/timezone.tmp /etc/timezone; then
        printf 'Time zone saved.\n'
    else
        printf 'Could not save the time zone. After login, run sudo dpkg-reconfigure tzdata.\n' >&2
    fi
    printf 'Preparing %s. This can take a few minutes. Please keep the box powered on.\n' "$lang"
    if t95_apply_locale "$lang"; then
        printf 'Language and region saved. Changes take effect at the next login.\n'
    else
        printf 'Language setup failed. After login, run sudo dpkg-reconfigure locales.\n' >&2
    fi
    # A regional setting failure must not block SSH or repeat account creation.
    return 0
}
