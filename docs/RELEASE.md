<a id="release-handbuch-t95-h616--axp313a"></a>

# 📦 Release-Handbuch: T95 H616 / AXP313A

**Deutsch** | [English](RELEASE.en.md)

Stand: 2026-12-29. Dieser **stabil getestete, hardwaregebundene** SD-Release gilt ausschließlich für
`H616-T95MAX-AXP313A-V3.0`. Er ist kein universelles T95-Image und verändert
die Android-eMMC nicht. Fotos zur Boardzuordnung stehen in der
[README](../README.md#hardware-fotos); individuelle Daten auf
dem Unterseitenfoto sind redigiert.

**Für die Einrichtung:** [Schritt-für-Schritt-Installation](INSTALLATION.md).
Dieses Handbuch beschreibt Release-Artefakte und Wartung.

<a id="release-identität"></a>

## 📋 Release-Identität

| Eigenschaft | Wert |
|---|---|
| Releasekanal | `v1.0.2` für beide RAM-Varianten |
| Projektstatus | stabil getestet auf `H616-T95MAX-AXP313A-V3.0` |
| System | Armbian 26.8.4 Trixie |
| Kernel | `6.18.48-current-sunxi64` |
| Bootmedium | microSD, eine Ext4-Partition ab Byte 4 MiB |
| Bootloader | signierter T95-TOC0-Loader bei Byte 8192 |
| DRAM / Ethernet | 2 / 4 GiB, DCDC3 1,36 V / AC300 EPHY (`end0`, 100 Mbit/s) |
| eMMC im Releaseweg | kein Lese- oder Schreibzugriff |

Die eMMC funktioniert als interner Blockspeicher und kann außerhalb des
öffentlichen SD-Releasewegs als ext4-Datenlaufwerk eingebunden werden. Ein
Armbian-Installations- und Bootversuch von eMMC war nicht erfolgreich; der
nachgewiesene und unterstützte Bootweg dieses Releases ist deshalb weiterhin
die microSD-Karte.

Das gehärtete generische Rohimage hat die SHA-256
`d755d622c180c05e9cedbe6f98d16e47f6787bbb9eab8f69d46be80255545570`
und ist 1.535.115.264 Byte groß. Es enthält kein verwendbares Root-Passwort,
keine SSH-Hostschlüssel, keine `authorized_keys`, keine Benutzerverzeichnisse
und keine `machine-id`.

Das Rootkonto ist im öffentlichen Download gesperrt. Beim ersten SSH-Start
erzeugt eine systemd-Abhängigkeit eigene Hostschlüssel **vor** `ssh.service`.
Armbians spätere Hostkey-Neuerzeugung ist für dieses Image deaktiviert, damit
die bereits eindeutigen Schlüssel erhalten bleiben.

Seit `v1.0.1` hält das Image im Linux-DTB den AXP313A-Regler `dcdc3` auf 1,36 V. Der Wert
entspricht der SPL-DRAM-Initialisierung und wurde mit vollständigen Kaltstarts
auf zwei Boxen der exakten Platinenrevision geprüft.

<a id="nachgewiesener-stand-und-grenzen"></a>

## ✅ Nachgewiesener Stand und Grenzen

Der zugrunde liegende SD-Start wurde auf echter Hardware mit UART geprüft:
TOC0-SPL, 2 GiB DRAM, AXP313/AC300-Vorinitialisierung, Ext4-Boot, Kernel,
systemd, `end0`, Link, DHCP und SSH. Der RP2040-Zero als externer 3,3-V-TTL-
Adapter (115200 Baud/8N1) ist im separaten
[UART-Adapterprojekt](https://github.com/Web-Developer-DB/rp2040-zero-uart-adapter)
dokumentiert.

Das Release verwendet das [auf beiden RAM-Varianten geprüfte Image](VALIDATION.md#ram-v102).
Gegenüber v1.0.1 unterscheiden sich nur zwei Bytes in U-Boot. Die signierte
erste Bootstufe, Partitionstabelle, DTB und ext4-Dateisystem sind identisch.
Der Abgleich mit privaten Quelldaten stammt aus dem ursprünglichen Audit für
v1.0.1. Das generische Image wurde für v1.0.2 ohne diese privaten Daten geprüft.
Der englische Installer und die manuelle Sprachwahl wurden auf einer 2-GB-Box getestet.

Andere Platinenrevisionen, WLAN, HDMI, Fernbedienung, Dauerlast und künftige
Kernel- oder Bootloader-Versionen erfordern eigene Tests.

<a id="öffentliche-release-assets-erzeugen"></a>

## 📦 Öffentliche Release-Assets erzeugen

Im Projektordner ausführen. Das Skript liest das Archiv und die
Härtungsmetadaten der Preview 1 lokal oder lädt sie von GitHub. Es prüft
beide Dateien, kontrolliert das Rohimage, extrahiert dessen Loader und DTB
und bündelt alle drei Hilfsskripte im Installer. Der XZ-Datenstrom bleibt
unverändert. Ein vorhandener Ausgabeordner bleibt erhalten.

```bash
bash build/create-t95-release-asset.sh v1.0.2
cd release-assets/v1.0.2
sha256sum -c SHA256SUMS
xz -t T95-H616-AXP313A-Armbian-26.8.4-6.18.48-v1.0.2.img.xz
bash install-t95-v1.0.2.sh --version
```

Genau diese sieben Dateien hochladen.

```text
T95-H616-AXP313A-Armbian-26.8.4-6.18.48-v1.0.2.img.xz
install-t95-v1.0.2.sh
RELEASE-MANIFEST.txt
HARDENING-METADATA.txt
T95-H616-AXP313A-u-boot-sunxi-with-spl.bin
T95-H616-AXP313A-tanix-6.18.dtb
SHA256SUMS
```

<a id="lokale-personalisierung-und-sd-schreibvorgang"></a>

## 🔑 Lokale Personalisierung und SD-Schreibvorgang

Das öffentliche Image ist vor der lokalen Personalisierung nicht per Passwort
loginfähig. Root ist gesperrt. Der Installer fragt zweimal verdeckt nach einem
eigenen, nichtleeren Passwort und schreibt dessen SHA-512-Hash nur in die
private Kopie; Passwort und Hash erscheinen nicht im Begleitmanifest.

Der maßgebliche Endanwenderweg steht in der [Installation](INSTALLATION.md).
Die [manuelle Alternative](INSTALLATION.md#manuelle-alternative-zur-sd-vorbereitung)
ersetzt ausschließlich deren SD-Vorbereitung. Image und Werkzeuge stammen
aus `v1.0.2`. Der Installer richtet die manuelle Zeitzonen- und Sprachwahl
beim ersten Login in der persönlichen Kopie ein.

Persönliche Images und `.t95-provisioned-manifest`-Dateien bleiben privat.
Der Schreiber akzeptiert wechselbare USB-Karten, prüft Manifest und Rücklese-
Hash und öffnet weder die T95-eMMC noch FEL. Nach der Prüfung die SD nur bei
vollständig ausgeschalteter Box einsetzen. Erstes SSH-Login: `root` mit dem
lokal gewählten Passwort, danach Armbian-Ersteinrichtung und normaler Benutzer.

<a id="den-geprüften-kernel-dtb-stand-schützen"></a>

## 🔒 Den geprüften Kernel-/DTB-Stand schützen

Nach der Ersteinrichtung die Armbian-Metapakete halten, damit ein automatisches
Upgrade nicht den H616-/DTB-/Ethernet-Stand ersetzt:

```bash
sudo apt-mark hold linux-image-current-sunxi64 linux-dtb-current-sunxi64
apt-mark showhold
uname -r
dpkg-query -W -f='${binary:Package}\t${Version}\t${Status}\n' \
  linux-image-current-sunxi64 linux-dtb-current-sunxi64
```

**Bei der Erstinstallation hier aufhören.** `apt-mark showhold` muss beide oben genannten Paketnamen enthalten. `uname -r` muss `6.18.48-current-sunxi64` melden. [Zurück zu Schritt 5](INSTALLATION.md#5-kernel-und-dtb-vor-updates-schützen) · [Nach der Installation](INSTALLATION.md#nach-der-installation)

<details>
<summary>Nur für ein bewusst geplantes Kernel- und DTB-Upgrade – Sperren entfernen</summary>

Vor einem bewusst geplanten Kernel-/DTB-Upgrade ein Vollbackup erstellen,
UART bereithalten und anschließend erneut Kaltstart, DTB, AC300 und Netzwerk
prüfen:

```bash
sudo apt-mark unhold linux-image-current-sunxi64 linux-dtb-current-sunxi64
sudo apt update
sudo apt full-upgrade
```

</details>

Die Sperre ersetzt keine Sicherheitsbewertung und ist keine pauschale
Abschaltung aller Debian-Sicherheitsupdates.

<a id="rebuild-grenze"></a>

## 🛠️ Rebuild-Grenze

Die Armbian-Quelle, U-Boot `v2024.04`/`25049ad560826f7dc1c4740883b0016014a59789`
und TF-A `v2.10`/`b6c0948400594e3cc4dbb5a4ef04b815d2675808` sind in lokalen
Artefakten festgehalten. Der finale TOC0-Loader wurde mit einem privaten
Experimentierschlüssel signiert. Dieser Schlüssel wird absichtlich nicht
veröffentlicht; der hashbelegte Loader im Release-Asset ist maßgeblich.

Die hostseitige Reihenfolge lautet: Armbian vorbereiten, DTB ableiten, Image
zusammensetzen, Image härten, gegen das private Quellartefakt auditieren, erst
dann das Release-Asset erzeugen. Details stehen in
[../build/README.md](../build/README.md). Bei Fehlern eMMC nicht als
Reparaturweg verwenden; stattdessen SD erneut aus dem geprüften Asset aufbauen
und UART-Daten privat sichern.
