<a id="änderungsinventar-armbian-basis--t95"></a>

# 📋 Änderungsinventar: Armbian-Basis → T95

**Deutsch** | [English](CHANGES_FROM_ARMBIAN.en.md)

[Änderungen nach ID](#änderungsmatrix) · [RAM-Erkennung](#change-ram) · [Installer](#change-release) · [Technische Referenz](TECHNICAL_REFERENCE.md) · [Startseite](../README.md)

Für v1.0.2 sind zwei Schritte entscheidend. Patch 0004 erweitert die RAM-Erkennung in U-Boot. Das Release übernimmt das geprüfte Preview-Image und liefert den englischen Installer mit. Die [Buildanleitung](../build/README.md) beschreibt die Voraussetzungen und die Grenzen der Reproduzierbarkeit.

<a id="ausgangsstand"></a>

## 📌 Ausgangsstand

- **Distribution** · Armbian 26.8.4, Debian 13 (Trixie)
- **Referenzboard** · Tanix TX6s / AXP313
- **Eingabeimage** · `Armbian_26.8.4_Tanix-tx6s-axp313_trixie_current_6.18.48_minimal.img.xz`
- **Eingabeimage-SHA-256** · `f08a37afef45bca2b2a727b2d5e48d1d7521ff533f7ebc0ec03f52ada677870c`
- **Kernel** · `6.18.48-current-sunxi64`
- **U-Boot** · v2024.04, Commit `25049ad560826f7dc1c4740883b0016014a59789`
- **TF-A** · v2.10, Commit `b6c0948400594e3cc4dbb5a4ef04b815d2675808`
- **Zielhardware** · Platine `H616-T95MAX-AXP313A-V3.0`
- **Bootmedium** · microSD; der getestete eMMC-Boot ist nicht der unterstützte Pfad

Die Eingabe wird durch `build/prepare-t95-tanix-6.18-source.sh` anhand fester
SHA-256-Prüfsummen verifiziert. Die konkreten Image-Dateien und Build-Artefakte
bleiben lokal bzw. werden nur als GitHub-Release-Asset veröffentlicht.

<a id="änderungsmatrix"></a>

## 📋 Änderungsmatrix

Die IDs sind stabil. Bei einer neuen Armbian-Version wird eine bestehende ID
aktualisiert oder eine neue ID ergänzt. Begründung und Nachweis bleiben erhalten.

Wähle eine ID für Dateien, Begründung und Nachweise.

| ID | Änderung | Ziel |
| --- | --- | --- |
| [BASE](#change-base) | Eingabe | Hashes prüfen |
| [BOOT](#change-boot) | Bootpfad | Start belegen |
| [TFA](#change-tfa) | BL31 | Übergabe prüfen |
| [DTB](#change-dtb) | Boarddaten | T95 erkennen |
| [ENV](#change-env) | Bootoptionen | Rootfs finden |
| [AXP313](#change-axp313) | DRAM-Timing | RAM starten |
| [RAM](#change-ram) | Patch 0004 | 2 / 4 GiB erkennen |
| [AC300](#change-ac300) | Ethernet | LAN aktivieren |
| [KMOD](#change-kmod) | Treiber | Kernel behalten |
| [HARDEN](#change-harden) | Härtung | Zugänge entfernen |
| [RELEASE](#change-release) | Installer | Karte erstellen |
| [SAMBA](#change-samba) | USB-Modul | Dateien teilen |
| [PORTING](#change-porting) | Portierung | Board prüfen |

<a id="change-base"></a>

### BASE · Eingabe

Das Vorbereitungsskript entpackt das Image offline und prüft die Hashes von Image und Rootfs. So beginnt jeder Build mit derselben unveränderten Eingabe.

- **Basis** · Geprüftes Tanix-Image
- **Dateien** · [`prepare-t95-tanix-6.18-source.sh`](../build/prepare-t95-tanix-6.18-source.sh)
- **Beim Portieren prüfen** · Image-Version, Layout und Rootfs-Hash
- **Nachweis** · `sha256sum`, `e2fsck -fn`

[Zur Übersicht](#änderungsmatrix)

<a id="change-boot"></a>

### BOOT · Bootpfad

Die eGON-/FEL-Referenz läuft nur im RAM. Zusammen mit dem optionalen T95-TOC0-/U-Boot-Loader lässt sich der Start vom Boot-ROM bis U-Boot schrittweise prüfen.

- **Basis** · Generischer Allwinner-Bootpfad
- **Dateien** · [`0001-t95-axp313-h616-fel-bringup.patch`](../build/patches/0001-t95-axp313-h616-fel-bringup.patch), [`build-h616-fel-egon.sh`](../build/build-h616-fel-egon.sh) · historisch [`build-t95-ac300-ext4boot.sh`](../build/build-t95-ac300-ext4boot.sh)
- **Beim Portieren prüfen** · SoC, Boot-ROM-Vertrag, SD-Offset, DRAM
- **Nachweis** · eGON-/TOC0-Header, UART-Banner

[Zur Übersicht](#änderungsmatrix)

<a id="change-tfa"></a>

### TFA · BL31

Der Build kombiniert die passende BL31-Firmware mit T95-U-Boot, damit die Übergabe zwischen den Bootstufen funktioniert.

- **Basis** · Passende TF-A-Version
- **Dateien** · [`fetch-h616-porting-sources.sh`](../build/fetch-h616-porting-sources.sh), [`build-h616-fel-egon.sh`](../build/build-h616-fel-egon.sh)
- **Beim Portieren prüfen** · SoC-Plattform und BL31-Kompatibilität
- **Nachweis** · gepinnter Commit und Artefakt-Hash

[Zur Übersicht](#änderungsmatrix)

<a id="change-dtb"></a>

### DTB · Boarddaten

Der T95-Name kennzeichnet den passenden Device Tree. Die H616- und AC300-Kompatibilität bleibt erhalten. DCDC3 hat für Minimum und Maximum denselben Wert von 1.360.000 µV, damit Linux die DRAM-Spannung später nicht absenkt.

- **Basis** · Tanix-TX6s-/AXP313-DTB
- **Dateien** · [`build-t95-tanix-6.18-dtb.sh`](../build/build-t95-tanix-6.18-dtb.sh)
- **Beim Portieren prüfen** · reale Platine, PHY-Adresse, MDIO, Clocks, Reset und DRAM-Rail
- **Nachweis** · `fdtget`, dekompilierte DTS, DTB-Hash, zwei Kaltstarts

[Zur Übersicht](#änderungsmatrix)

<a id="change-env"></a>

### ENV · Bootoptionen

Die Bootkonfiguration wählt das T95-DTB, die serielle Konsole und das ext4-Rootfs. Die erprobten Diagnoseparameter bleiben aktiv.

- **Basis** · Generische Armbian-Bootauswahl
- **Dateien** · [`assemble-t95-tanix-6.18-ext4-image.sh`](../build/assemble-t95-tanix-6.18-ext4-image.sh) und erzeugtes `armbianEnv.txt`
- **Beim Portieren prüfen** · Kernelpfad, Root-UUID und Konsole
- **Nachweis** · Inhalt und Hash von `armbianEnv.txt`, UART-Log

[Zur Übersicht](#änderungsmatrix)

<a id="change-axp313"></a>

### AXP313 · DRAM-Timing

Der SPL initialisiert den DDR3-Speicher der 2-GB-Referenzbox mit 600 MHz. Beim AXP313A bleiben SPL und Linux-DTB für DCDC3 auf 1,36 V abgestimmt. Damit bleibt die Spannung nach der Übergabe an Linux stabil.

- **Basis** · Boardabhängige SPL-/DRAM-Initialisierung
- **Dateien** · [`0001-t95-axp313-h616-fel-bringup.patch`](../build/patches/0001-t95-axp313-h616-fel-bringup.patch), [`build-t95-tanix-6.18-dtb.sh`](../build/build-t95-tanix-6.18-dtb.sh)
- **Beim Portieren prüfen** · RAM-Typ, Kapazität, PMIC-Spannung und Frequenz
- **Nachweis** · SPL meldet `DRAM: 2048 MiB`; `fdtget` meldet zweimal `1360000`; Kaltstart (2-GB-Referenzbox). [Beide RAM-Varianten](#change-ram)

[Zur Übersicht](#änderungsmatrix)

<a id="change-ram"></a>

### RAM · Patch 0004

Bei H616 mit TOC0 und AArch64 erhöht Patch 0004 die Prüfgrenze von U-Boot v2024.04 von 2 auf 4 GiB. U-Boot meldet Linux die erkannte Größe. Der signierte SPL, TF-A, die Device Trees und die Linux-Partition bleiben bytegleich. [Preview-Build](../build/README.md#ram-v102)

- **Basis** · Generisches v1.0.1-Image mit TOC0 ohne eGON-Angabe zur RAM-Größe
- **Dateien** · [`0004-t95-h616-toc0-ram-probe.patch`](../build/patches/0004-t95-h616-toc0-ram-probe.patch), [`build-t95-4gib-preview.sh`](../build/build-t95-4gib-preview.sh)
- **Beim Portieren prüfen** · TOC0, Architektur und tatsächlich erkannte Kapazität beider RAM-Varianten
- **Nachweis** · [RAM-Messwerte für v1.0.2](VALIDATION.md#ram-v102) auf der 2- und der 4-GB-Box

[Zur Übersicht](#änderungsmatrix)

<a id="change-ac300"></a>

### AC300 · Ethernet

Die Vorinitialisierung des AC300-EPHY über RMII und die PHY-Beschreibung im DTB ermöglichen die Schnittstelle `end0`, den Ethernet-Link und die Adressvergabe per DHCP.

- **Basis** · Ethernet nicht für jede T95-Revision garantiert
- **Dateien** · [`0002-t95-ac300-preinit-command.patch`](../build/patches/0002-t95-ac300-preinit-command.patch) und T95-DTB
- **Beim Portieren prüfen** · PHY, Reset, Clock, MAC, MDIO und Linkgeschwindigkeit
- **Nachweis** · Kernel-Log, Link/DHCP, `iperf3`

[Zur Übersicht](#änderungsmatrix)

<a id="change-kmod"></a>

### KMOD · Treiber

Der finale 6.18-Aufbau nutzt den vorhandenen Kernel und Treiber. Experimentelle Initramfs- und Treiberversionen dienen nur der Diagnose.

- **Basis** · Kernel-Userspace bleibt Armbian-Standard
- **Dateien** · historische Kompatibilität in [`0003-linux-6.12-ac300-phy-compat.patch`](../build/patches/0003-linux-6.12-ac300-phy-compat.patch) · 6.18 nutzt den vorhandenen Treiberpfad
- **Beim Portieren prüfen** · Kernel-ABI, Modulpfad und Initramfs-Reihenfolge
- **Nachweis** · `modinfo`, Initramfs-Inventar, UART-Log

[Zur Übersicht](#änderungsmatrix)

<a id="change-harden"></a>

### HARDEN · Härtung

Die Härtung sperrt das Rootkonto, entfernt vorhandene Hostschlüssel, leert die `machine-id` und bereinigt freie Blöcke. Neue Hostschlüssel entstehen vor dem Start von `sshd` auf der Box. Das öffentliche Image enthält keine lokalen Zugangsdaten.

- **Basis** · Rohimage ist nicht als öffentlicher Zugangspunkt gedacht
- **Dateien** · [`harden-t95-release-image.sh`](../build/harden-t95-release-image.sh), [`audit-t95-generic-release-image.sh`](../build/audit-t95-generic-release-image.sh)
- **Beim Portieren prüfen** · Härtung nach jedem Image-Update erneut prüfen
- **Nachweis** · Härtungsmanifest, Read-only-Audit, Geheimnisscan

[Zur Übersicht](#änderungsmatrix)

<a id="change-release"></a>

### RELEASE · Installer

Die [Paketierung von v1.0.2](../build/README.md#package-v102) prüft `v1.0.2-4gib-preview.1` und übernimmt das XZ-Archiv unverändert. Manifest und Prüfsummen gehören zum Release.

Lade für die [Installation](INSTALLATION.md) `install-t95-v1.0.2.sh` herunter. Der englische Installer basiert auf [`install-t95-release.sh`](../tools/install-t95-release.sh) und enthält drei Helfer. [`provision-t95-release-image.sh`](../tools/provision-t95-release-image.sh) personalisiert die lokale Kopie, [`t95-first-login.sh`](../tools/t95-first-login.sh) führt durch den Erststart und [`write-t95-provisioned-image-to-sd.sh`](../tools/write-t95-provisioned-image-to-sd.sh) schreibt die persönliche Kopie auf die Karte.

Der historische Schreiber [`write-t95-release-image-to-sd.sh`](../tools/write-t95-release-image-to-sd.sh) lehnt öffentliche Images mit gesperrtem Rootkonto (`generic_root_locked`) ab.

- **Basis** · Kein Image im Git-Verlauf
- **Dateien** · [`create-t95-release-asset.sh`](../build/create-t95-release-asset.sh) → [`package-t95-v1.0.2.sh`](../build/package-t95-v1.0.2.sh)
- **Beim Portieren prüfen** · Zielgerät stets mit `lsblk` ermitteln; nur wechselbare SD
- **Nachweis** · SHA-256, Größen-/TOC0-/ext4-Prüfung

[Zur Übersicht](#änderungsmatrix)

<a id="change-samba"></a>

### SAMBA · USB-Modul

Das optionale Samba-Modul bindet USB-Laufwerke automatisch ein und gibt Dateien im Netzwerk frei. Richte es erst ein, wenn Linux und Netzwerk stabil laufen.

- **Basis** · Nicht Bestandteil des Minimalimages
- **Dateien** · [`server/samba-usb/`](../server/samba-usb/README.md)
- **Beim Portieren prüfen** · Pakete, Mountregeln, Benutzer und USB-Dateisystem
- **Nachweis** · Installations- und Restore-Checklisten · [Prüfstand der USB-Verwaltung](../server/samba-usb/docs/RESTORE-CHECKLIST.md)

[Zur Übersicht](#änderungsmatrix)

<a id="change-porting"></a>

### PORTING · Portierung

Die öffentlichen Werkzeuge für den Linux-PC unterstützen erste Tests einer anderen H616-Platine vor Schreibzugriffen auf SD oder eMMC. Für eigene TOC0-Tests lässt sich ein eigener Schlüssel nutzen.

- **Basis** · Keine neue Armbian-Imageänderung
- **Dateien** · [`PORTING.md`](../docs/PORTING.md), [`setup-h616-porting-host.sh`](../build/setup-h616-porting-host.sh), [`fetch-h616-porting-sources.sh`](../build/fetch-h616-porting-sources.sh), [`build-h616-toc0-test.sh`](../build/build-h616-toc0-test.sh)
- **Beim Portieren prüfen** · UART, FEL, Secure Boot und reale Boardwerte
- **Nachweis** · Host-Check, Quell-Commits, eGON-Manifest und UART-Log

[Zur Übersicht](#änderungsmatrix)

<a id="was-unverändert-bleibt"></a>

## ℹ️ Was unverändert bleibt

- Debian-/Armbian-Userspace und der geprüfte 6.18-Kernel werden als Basis
  übernommen; ein Kernel-Neubau ist für das finale 6.18-Image nicht erforderlich.
- Die interne eMMC wird vom öffentlichen Releaseweg weder gelesen noch
  überschrieben. Sie kann nach dem Boot als separates ext4-Datenlaufwerk genutzt
  werden, ist aber kein vorausgesetztes Bootmedium.
- USB, Rootfs-Grundstruktur und Standardpakete werden nicht wegen Samba oder
  Ethernet neu erfunden. Samba ist eine optionale Nachinstallation.
- Das private Labor bleibt außerhalb des öffentlichen Repositorys: keine
  Captures, Backups, Rohimages, individuellen Hardwarekennungen oder privaten
  Schlüssel.

<a id="portierung-auf-eine-andere-h616-box"></a>

## 🧭 Portierung auf eine andere H616-Box

1. **Baseline prüfen:** Armbian-Version, Kernel, Partitionierung und Rootfs-Hash
   festhalten (`BASE`).
2. **Bootkette isolieren:** zuerst TOC0-Header, SD-Offset, DRAM und PMIC testen
   (`BOOT`, `TFA`, `AXP313`, [`RAM`](#change-ram)).
3. **DTB anpassen:** nur belegte Boarddaten ändern; PHY-Adresse, Reset, Clocks,
   UART und Rootpfad mit UART-Log und Schaltbild abgleichen (`DTB`, `ENV`).
4. **Ethernet separat prüfen:** AC300/RMII und Link testen, bevor Initramfs- oder
   Samba-Schichten verändert werden (`AC300`, `KMOD`).
5. **Release härten:** jedes neue Image offline auditieren; lokale Passwörter
   ausschließlich nach dem Download bzw. vor dem eigenen SD-Schreibvorgang
   einsetzen (`HARDEN`, `RELEASE`).

Bei einem Fehler wird nur die betroffene Stufe geändert. Ein neuer Kernel oder
ein eMMC-Schreibvorgang ist kein Ersatz für fehlende Hardware-Nachweise.

<a id="marker-in-den-skripten"></a>

## 🔎 Marker in den Skripten

Öffentliche Build- und Schreibskripte verwenden kurze, einheitliche Kommentare:

- `ARMBIAN-BASE` kennzeichnet einen unveränderten Armbian-Schritt.
- `T95-CHANGE` kennzeichnet eine projektspezifische Änderung.
- `PORTING-NOTE` nennt Werte, die bei einer anderen Platine erneut geprüft
  werden müssen.

Die Marker sind Navigationshilfen und ersetzen nicht die Prüfsummen- und
UART-Nachweise in diesem Dokument.

<a id="pflege-bei-neuen-releases"></a>

## 🔄 Pflege bei neuen Releases

1. Neue Armbian-Eingabe mit Version, Commit/Hash und Layout in `BASE` eintragen.
2. Betroffene Patch-, DTB-, Build- und Release-IDs aktualisieren.
3. Nur die geänderten Portierungsstellen markieren; Standardteile als
   `ARMBIAN-BASE` belassen.
4. Build, Audit, Geheimnisscan und Dokumentationslinks ausführen.
5. Erst danach Release-Manifest, `README.md` und dieses Inventar gemeinsam
   committen.
