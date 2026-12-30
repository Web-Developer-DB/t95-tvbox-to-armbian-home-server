<a id="technische-referenz-des-geprüften-t95-aufbaus"></a>

# 📚 Technische Referenz des geprüften T95-Aufbaus

**Deutsch** | [English](TECHNICAL_REFERENCE.en.md)

**Was möchtest du wissen?**

- **Was wurde an Armbian geändert?** [Bootkette und Kernel](#armbian-standard-und-t95-anpassungen) · [Patches und Skripte](CHANGES_FROM_ARMBIAN.md#änderungsmatrix)
- **Was ist getestet?** [Messwerte der Referenzbox](#nachgewiesener-stand) · [2 und 4 GB RAM](VALIDATION.md#ram-v102) · [Offene Prüfungen](VALIDATION.md#abnahme-der-installationsanleitung)
- **Wo liegen die Daten?** [eMMC im Referenzaufbau](#emmc-als-internes-datenlaufwerk) · [Speicherort für Samba wählen](../server/samba-usb/README.md#welchen-speicherort-soll-ich-wählen)
- **Wie baue ich das Image?** [Layout und Release](RELEASE.md) · [Build und Paketierung](../build/README.md#package-v102)
- **Meine Platine weicht ab.** Installation anhalten und [Hardware bestimmen](HARDWARE_IDENTIFICATION.md). Für Entwickler geht es zur [Portierung](PORTING.md) und zur [UART-Diagnose](UART_BRINGUP.md).

Die Messwerte gelten für den jeweiligen Testaufbau. Sie geben keine Mindestanforderungen vor.

[Zur Installation](INSTALLATION.md) · [Schritt 5 – Paketsperren](INSTALLATION.md#5-kernel-und-dtb-vor-updates-schützen) · [Startseite](../README.md)

<a id="armbian-standard-und-t95-anpassungen"></a>

## 🧩 Armbian-Standard und T95-Anpassungen

Als Ausgangspunkt dient ein offizielles Armbian-Image für die verwandte
Tanix-TX6s-/AXP313-Plattform: Armbian 26.8.4, Debian 13 Trixie und Kernel
`6.18.48-current-sunxi64`. Kernel, Initramfs und das Debian-Root-Dateisystem
werden im nachgewiesenen T95-6.18-Aufbau weitgehend unverändert übernommen.
Eine eigene Bootkette startet das System auf der T95.

> [!CAUTION]
> **UART-ADAPTER VOR DER PORTIERUNG ANSCHLIESSEN:** Vor jeder Portierung
> einer ähnlichen Platine einen **3,3-V-TTL-UART-Adapter** anschließen und den Bootlog aufzeichnen. Nur damit lassen sich
> Fehler in TOC0/U-Boot, DRAM/PMIC, DTB oder Kernel unterscheiden, bevor
> Änderungen an der Armbian-Basis vorgenommen werden. Ein RP2040-Zero kann
> mit der passenden Firmware als Adapter dienen. Siehe [RP2040-Zero-UART-Adapterprojekt](https://github.com/Web-Developer-DB/rp2040-zero-uart-adapter).
> Verwende 115200 Baud, 8N1 und gemeinsame Masse; 5-V-TTL und echtes RS-232
> dürfen nicht direkt an der Platine angeschlossen werden.

<details>
<summary>Bauteile und Bootparameter im Detail – was muss ich beim Portieren prüfen?</summary>

- **Kernel und Rootfs** · Der finale 6.18-Aufbau übernimmt beides von Armbian. Beim Portieren zunächst Kernelversion und Treiberbestand beibehalten.
- **U-Boot und TOC0** · Der T95-Loader liegt ab Byte 8192 und lädt von `mmc 0:1`. SoC, DRAM, PMIC und die Anforderungen des Boot-ROM prüfen.
- **RAM ab v1.0.2** · [Patch 0004](CHANGES_FROM_ARMBIAN.md#change-ram) hebt die Prüfgrenze von U-Boot auf 4 GiB an. U-Boot erkennt die Speichergröße beim Start.
- **TF-A und BL31** · Die TF-A-Version muss zu T95-U-Boot, SoC und Platine passen. Die BL31-Kompatibilität prüfen.
- **DTB** · Der Tanix-TX6s-/AXP313-DTB erhält einen T95-Namen und die AC300-/RMII-Beschreibung. DCDC3 bleibt bei 1,36 V. Regler, PHY-Adresse, MDIO, Takt und Reset an der Zielplatine prüfen.
- **`armbianEnv.txt`** · Die generische Bootauswahl weicht der T95-Konfiguration mit eigenem DTB, serieller Konsole, ext4-Root und Diagnoseparametern. Nur belegte Gerätewerte ändern.
- **AC300-Ethernet** · U-Boot und DTB bereiten `end0` vor. PHY, Reset, Takt, MAC und Link für jede Revision separat messen.
- **`clk_ignore_unused nohz=off`** · Die zusätzlichen Parameter dienen vorläufig der Diagnose und Stabilisierung. Nach erfolgreichem Boot beide getrennt testen.
- **Härtung des Rohimages** · Root sperren, Hostschlüssel entfernen und vor `sshd` neu erzeugen lassen. Zugangsdaten erst lokal eintragen.
- **Samba und USB** · Das separate Modul unter `server/samba-usb/` erst einrichten, wenn Linux und Netzwerk stabil laufen.

</details>

Für diese Platine ist daher **nur das Austauschen des DTB nicht ausreichend**:
Ein ungeeigneter U-Boot-/TOC0-Loader kann bereits vor dem Kernel hängen bleiben.
Umgekehrt muss für einen reinen Kernel- oder Userspace-Fehler nicht sofort die
gesamte Armbian-Basis geändert werden. Die bewährte Reihenfolge ist:

1. **Kein U-Boot-Banner:** zuerst Loader, TOC0-Offset, SD-Layout und UART prüfen.
2. **U-Boot startet, DRAM/PMIC scheitert:** nur DRAM-, AXP313- oder Boardparameter
   des Loaders untersuchen.
3. **Kernel startet, aber bleibt früh hängen:** DTB, Kernelversion und
   `armbianEnv.txt` vergleichen; Rootfs zunächst unverändert lassen.
4. **Linux läuft, Ethernet fehlt:** AC300-/PHY-Knoten, RMII, Reset und Clock
   prüfen; Samba oder eMMC sind dafür nicht relevant.
5. **Linux und Netzwerk laufen:** erst dann optionale Schichten wie Samba,
   USB-Automount und eMMC-Datenablage einrichten.

Diese Trennung erleichtert Portierungen: Für eine ähnliche Platine werden
zunächst Kernel und Rootfs aus dem passenden Armbian-Image übernommen und nur
die nachweislich boardabhängigen Teile angepasst. Änderungen am Kernel oder am
Rootfs sind erst dann gerechtfertigt, wenn UART-Log und DTB-Prüfung zeigen,
dass die Bootkette bereits funktioniert.

Die vollständige Zuordnung von Armbian-Ausgangspunkt, Patch, Build-Skript,
Resultat, Portierungsprüfung und Nachweis steht im
[Änderungsinventar](CHANGES_FROM_ARMBIAN.md). Dort sind auch die bewusst
unveränderten Bestandteile und die Pflegeanforderungen für neue Armbian-Releases
festgehalten.

<a id="geprüfte-hardware-und-software"></a>

## 🔎 Geprüfte Hardware und Software

Die folgenden Messungen beziehen sich auf die 2-GB-Referenzplatine.
Release v1.0.2 unterstützt auch die 4-GB-Variante derselben Platine.
Siehe [RAM-Testergebnisse](VALIDATION.md#ram-v102).

| Bereich | Nachgewiesene Konfiguration |
| --- | --- |
| Platine | `H616-T95MAX-AXP313A-V3.0` |
| SoC | Allwinner H616, 4 × Cortex-A53 |
| PMIC | AXP313A |
| Arbeitsspeicher | 2 GiB DRAM |
| Ethernet | Allwinner AC300 EPHY, RMII, 100 Mbit/s Full Duplex |
| Systemmedium | 128-GB-microSD (`/dev/mmcblk0`) |
| Interner Speicher | ca. 32-GB-eMMC (`/dev/mmcblk2`), Lesen/Schreiben geprüft; als ext4-Datenlaufwerk nutzbar |
| Distribution | Armbian 26.8.4, Debian 13 Trixie |
| Kernel | `6.18.48-current-sunxi64` |
| DTB | `sun50i-h616-t95-axp313-tanix-6.18.dtb` |
| Bootmedium | microSD, TOC0-Loader ab Byte 8192 |

<a id="nachgewiesener-stand"></a>

## ✅ Nachgewiesener Stand

Die Tabelle beschreibt den **Referenzaufbau**. Die neuere USB-Verwaltung hat einen eigenen Prüfstand.

| Test | Ergebnis am Referenzaufbau |
| --- | --- |
| SD-Boot mit eigenem TOC0-/U-Boot | ✅ eMMC bleibt dabei unverändert |
| DRAM-Initialisierung | ✅ 2 GiB erkannt |
| Ethernet / DHCP / SSH | ✅ `end0`, 100 Mbit/s, IPv4/IPv6 und DNS getestet |
| Endanwender-Start | ✅ Start aus ausgeschaltetem Zustand von microSD geprüft |
| Sauberes Herunterfahren | ✅ kontrolliertes Herunterfahren im Betrieb geprüft |
| Dateizugriff | ✅ Dateien über den eingerichteten Serverpfad erreichbar |
| eMMC als ext4-Datenlaufwerk | ✅ als Speicher für Daten geprüft, separat einbinden |
| Armbian-Boot von eMMC | ❌ Installation und Start von eMMC fehlgeschlagen. Für den Start microSD verwenden. |
| CPU-Dauerlast | ✅ 4 Worker, 10 Minuten, ca. 62 °C maximal |
| microSD-I/O | ✅ etwa 22–23 MB/s Lesen und 21,5 MB/s Schreiben |
| eMMC-I/O | ✅ ca. 63,8–77,4 MB/s Lesen; Schreiben für diesen Stand nicht belastbar gemessen |
| eMMC-Gesundheit | ✅ Life Time A/B und Pre-EOL jeweils `0x01` |
| SSH-Dashboard | ✅ dokumentierte Schritte vom Projektbetreiber am 17.10.2026 geprüft und bestätigt |
| Bluetooth-Musikplayer | ✅ dokumentierte Schritte vom Projektbetreiber am 17.10.2026 geprüft und bestätigt; separat einzurichten |
| WLAN / GPU / weitere Audio-Ausgänge | ⚠️ im Referenztest nicht geprüft |
| Samba `T95-DATA` | ✅ authentifizierte SMB2/SMB3-Freigabe getestet |
| USB-Automount und dynamische Usershares | ✅ Label-/Fallback-Namen, Auswurf und Wiedereinstecken getestet |
| VLC-Wiedergabe über SMB | ✅ lokale Netzwerk-Wiedergabe erfolgreich geprüft |

**Neuere USB-Verwaltung** · Für einen exFAT-Stick wurden Lesen und Schreiben über Samba, sicheres Auswerfen und Wiedereinstecken auf der T95 bestätigt. Tests mit weiteren Dateisystemen und mehreren Laufwerken sind noch offen. [Aktuelle USB-Checkliste](../server/samba-usb/docs/RESTORE-CHECKLIST.md)

Start, Herunterfahren und Dateizugriff wurden am Referenzaufbau geprüft. Die [Abnahme der fünf Installationsschritte](VALIDATION.md#abnahme-der-installationsanleitung) steht separat aus. Langzeitmessungen, weitere Peripherie und die endgültige Kernel-/Timer-Konfiguration bleiben mögliche Folgearbeiten.

<a id="emmc-als-internes-datenlaufwerk"></a>

## 💽 eMMC als internes Datenlaufwerk

**Speicherort prüfen.** Beim empfohlenen [Samba-Aufbau](../server/samba-usb/README.md#welchen-speicherort-soll-ich-wählen) liegt `T95-DATA` auf der System-SD. Die Messwerte hier beziehen sich auf eine separat eingerichtete eMMC. Vor Partitionierung und Formatierung deren Inhalt separat sichern. Ein SD-Backup erfasst ihn nicht.

Die T95 besitzt neben dem microSD-Steckplatz einen internen eMMC-Speicher. Unter
Armbian wird er als `/dev/mmcblk2` mit einer nutzbaren Kapazität von etwa
29,1 GiB erkannt (entspricht nominell 32 GB). Die vom eMMC-Standard
bereitgestellten Bootbereiche sind ebenfalls vorhanden:

```text
/dev/mmcblk2boot0   4 MiB
/dev/mmcblk2boot1   4 MiB
```

Für diesen Test wurde der Nutzbereich als eigene ext4-Datenpartition
eingerichtet:

```text
/dev/mmcblk2p1   ext4   Label: T95-DATA   Mountpoint: /srv/T95-DATA
```

Die konkrete UUID wird absichtlich nicht dokumentiert. Sie gehört zur jeweils
verwendeten eMMC-Partition und muss bei einer eigenen Einrichtung mit
`blkid` bzw. `findmnt` ermittelt werden.

### Leistung und Verschleiß

Die protokollierten sequenziellen Lesetests ergaben:

| Medium / Test | Ergebnis |
| --- | ---: |
| eMMC, direkter Lesetest | ca. 77,4 MB/s |
| eMMC, `hdparm` | ca. 63,8 MB/s |
| microSD, Lesen | ca. 23,4 MB/s |
| microSD, Schreiben | ca. 21,5 MB/s |

Damit liest die eMMC ungefähr drei Mal schneller als die verwendete microSD.
Ein belastbarer eMMC-Schreibwert liegt für diesen Versuchsstand nicht vor und
wird deshalb nicht angegeben.

Die eMMC-Health-Register wurden mit `mmc-utils` geprüft:

```text
DEVICE_LIFE_TIME_EST_TYP_A = 0x01
DEVICE_LIFE_TIME_EST_TYP_B = 0x01
PRE_EOL_INFO               = 0x01
```

`0x01` steht bei den beiden Lifetime-Feldern für etwa 0–10 % der
spezifizierten Lebensdauer und beim Pre-EOL-Feld für einen normalen Zustand.
Die getestete eMMC zeigte somit keinen nennenswerten Verschleiß. Diese
Hersteller-Schätzwerte ersetzen keine Backups und sind keine Garantie für die
zukünftige Lebensdauer.

### Bootstrategie

Ein vollständiger Armbian-Start von der eMMC wurde versucht, war mit dem
generischen eMMC-Bootloader auf dieser konkreten H616-/AXP313A-Platine jedoch
nicht zuverlässig möglich. Das Problem lag im Bootpfad, nicht an der
Dateisystem- oder eMMC-Gesundheit. Der Testaufbau verwendete folgende Aufteilung.

```text
microSD  → TOC0-/U-Boot und Armbian-System
eMMC     → dauerhaftes ext4-Datenlaufwerk (T95-DATA)
```

Das öffentliche SD-Release lässt die Android-eMMC unverändert. Wer die eMMC als Datenlaufwerk nutzen möchte, muss sie nach einer eigenen Sicherung partitionieren, formatieren und dauerhaft einbinden. Erst dann lässt sich die schnelle interne Ablage für Backups, Samba-Dateien und andere Serverdaten nutzen. Ohne eigene Einbindung bleibt ein Verzeichnis unter `/srv/T95-DATA` auf der System-SD.

Das integrierte Ethernet ist auf 100 Mbit/s begrenzt; gemessen wurden etwa
94,5 Mbit/s beziehungsweise ungefähr 11–12 MB/s Nutzdaten pro Sekunde. Bei
Samba-Zugriffen ist daher das Netzwerk und nicht die eMMC der limitierende
Faktor.

<a id="beispiel-einer-erfolgreichen-ssh-sitzung"></a>

## 🖥️ Beispiel einer erfolgreichen SSH-Sitzung

### SSH-Statusansicht

Die folgende anonymisierte Sitzung zeigt den erfolgreichen Armbian-Start und
die verfügbaren Systeminformationen nach der SSH-Anmeldung. Netzwerkadressen,
der letzte Login-Absender und der lokale Hostname wurden durch
Dokumentationswerte ersetzt.

![Anonymisierte SSH-Statusansicht der T95 unter Armbian](images/t95-ssh-status-redacted.png)

> [!NOTE]
> **Datenschutz-Hinweis:** Das Bild basiert auf einer echten SSH-Sitzung des
> getesteten Systems, ist für die Veröffentlichung aber sichtbar bereinigt.
> LAN-/WAN-Adressen, IPv6-Adressen, der letzte Login-Absender und der lokale
> Hostname wurden durch neutrale Dokumentationswerte ersetzt. Es handelt sich
> daher nicht um eine unveränderte Live-Aufnahme.

[SSH-Dashboard](SSH_DASHBOARD.md) · [UART-Diagnose](UART_BRINGUP.md) · [Zurück zu Schritt 5](INSTALLATION.md#5-kernel-und-dtb-vor-updates-schützen) · [Startseite](../README.md)
