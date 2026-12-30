<a id="boot-troubleshooting-mit-uart"></a>

# 🛟 Boot-Troubleshooting mit UART

**Deutsch** | [English](BOOT_TROUBLESHOOTING.en.md)

Diese Reihenfolge verhindert, dass ein früher Bootfehler fälschlich als
Kernel-, Netzwerk- oder Samba-Problem behandelt wird. Ein sichtbarer
HDMI-Bildschirm ersetzt das UART-Protokoll nicht.

<a id="fehlerkette"></a>

## 🔎 Fehlerkette

Suche den letzten sichtbaren Zustand im UART-Log.

**Kein Text, auch nicht in FEL** · Verkabelung, Pegel oder Strom

- Prüfen – 3,3 V TTL, GND, RX/TX gekreuzt, 115200 8N1, Stromversorgung
- **Vermeiden** – 5-V-TTL oder RS-232 anschließen

**FEL wird nicht erkannt** · OTG-/Boot-ROM-Pfad

- Prüfen – ausgeschaltetes Gerät, OTG-Port, UBOOT-Taste nur nach Boardbeleg
- **Vermeiden** – eMMC löschen

**`eGON.BT0` startet, kein `DRAM:`** · SPL, PMIC oder DRAM

- Prüfen – PMIC, DRAM-Typ/-Takt und Boardparameter
- **Vermeiden** – DTB oder Rootfs ändern

**`DRAM:` sichtbar, kein U-Boot-Banner** · SPL/U-Boot-Übergang

- Prüfen – BL31-/U-Boot-Paar, Build-Header, UART
- **Vermeiden** – Linux neu installieren

**U-Boot-Banner, kein `Starting kernel`** · SD-Pfad, DTB oder Bootskript

- Prüfen – Bootpartition, `armbianEnv.txt`, Root-UUID
- **Vermeiden** – eMMC als Bootziel wählen

**Kernel startet, Rootfs fehlt** · Rootgerät oder Dateisystem

- Prüfen – `root=`, PARTUUID/UUID, ext4-Integrität
- **Vermeiden** – DHCP oder Samba untersuchen

**Login sichtbar, kein Netzwerk** · PHY/DTB/Userspace

- Prüfen – `end0`, Link, DHCP-Journal
- **Vermeiden** – Bootloader austauschen

<a id="protokoll-aufnehmen"></a>

## 📝 Protokoll aufnehmen

Der RP2040-Adapter und das Capture-Skript gehören zum separaten Projekt
[`rp2040-zero-uart-adapter`](https://github.com/Web-Developer-DB/rp2040-zero-uart-adapter).
Nach dessen Einrichtung:

```bash
python3 tools/capture_uart.py /dev/ttyACM0 \
  --baud 115200 --duration 180 --prefix captures/boot
```

Das Gerät erst nach dem Start der Aufzeichnung einschalten. Den Log als Text
speichern; vor einer Veröffentlichung IP-Adressen, MAC-Adressen, UUIDs,
Seriennummern, lokale Pfade und Zugangsdaten entfernen.

<a id="referenz"></a>

## 📚 Referenz

Die bereinigten Soll-Marker stehen unter
[`docs/reference-logs/`](reference-logs/README.md). Sie dienen nur der
Einordnung der Bootstufe; sie ersetzen keine Messung auf der eigenen Platine.

<a id="abbruch-und-rückweg"></a>

## ↩️ Abbruch und Rückweg

Bei einem unbekannten Fehler nicht mehrere Änderungen kombinieren. Die
bekannte funktionierende SD-Karte einsetzen, Original-Firmware-Backup
aufbewahren, die eMMC unverändert lassen und mit dem letzten eindeutigen
UART-Marker zur passenden Portierungsstufe zurückkehren.
