<a id="t95--armbian-home-server-v101"></a>
<a id="t95--armbian-home-server-v102"></a>

# T95 Armbian v1.0.2 – Ein Image für 2 und 4 GB RAM

**Nur für die Allwinner-H616-Platine `H616-T95MAX-AXP313A-V3.0`.**
U-Boot erkennt beim Start die Größe des Arbeitsspeichers. Beide Varianten
verwenden dasselbe microSD-Image mit Armbian 26.8.4, Debian 13 Trixie und
Linux `6.18.48-current-sunxi64`. Vergleiche vorab die [Platinenfotos](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/blob/v1.0.2/README.md#hardware-fotos).
Die Beschriftung auf dem Gehäuse kann abweichen.

[Deutsche Anleitung](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/blob/v1.0.2/docs/INSTALLATION.md) · [English guide](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/blob/v1.0.2/docs/INSTALLATION.en.md)

<a id="installation"></a>

## Installation mit einem Befehl

Öffne Bash auf einem Linux-PC als normaler Benutzer. Verwende einen
USB-Kartenleser und prüfe die [benötigten Werkzeuge](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/blob/v1.0.2/docs/INSTALLATION.md).
**Der Schreibvorgang löscht den gesamten ausgewählten USB-Datenträger.**
Bewahre deine funktionierende Karte als Reserve auf. Die interne Android-eMMC bleibt unverändert.

```bash
t95=$(curl -fsSL 'https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/releases/download/v1.0.2/install-t95-v1.0.2.sh') && sha256sum -c <(echo 'f4ca72c4c507045278a1b32a90672f38f1df20c17b2e922413f1a81bc45a8367  -') <<< "$t95" && bash -c "$t95"
```

1. Der Befehl prüft den englischen Installer. Dieser lädt das Image und
   prüft die Datei. Das Rootkonto im öffentlichen Image ist gesperrt. Gib
   zweimal dein Passwort ein. Halte die persönliche Kopie und ihr Manifest privat.
2. Antworte mit **Y**. Prüfe Größe, Modell und Seriennummer, gib den exakten
   Gerätepfad ein und warte auf `SD card written, read back and verified.`
3. Setze die Karte bei ausgeschalteter T95 ein, verbinde Ethernet und
   starte die Box. Die IP-Adresse findest du im Router. Prüfe den neuen
   SSH-Hostschlüssel vor der Anmeldung als `root`. Richte das Konto ein und
   wähle Land, Zeitzone und Sprache manuell. Die Standortabfrage entfällt.
4. Melde dich als normaler Benutzer an. Sperre **vor dem ersten Update**
   die Kernel- und Device-Tree-Pakete bis zur Prüfung einer neuen Version.

```bash
sudo apt-mark hold linux-image-current-sunxi64 linux-dtb-current-sunxi64
apt-mark showhold
free -h
```

<a id="änderung-in-v101-dram-stabilität"></a>
<a id="was-geprüft-ist-und-welche-grenzen-gelten"></a>

## Änderungen und Testergebnisse

U-Boot prüft den RAM jetzt bis 4 GiB. Die signierte erste Bootstufe und
die DRAM-Spannung von 1,36 V aus v1.0.1 bleiben erhalten. Das Image ist
bytegleich mit Preview 1. Wer diese Preview bereits nutzt, hat dieselbe
RAM-Erkennung. Das neue Erststartmenü gilt für frisch vorbereitete Karten.

- **2-GB-Box** — 1,9 GiB sichtbar. Der überarbeitete Installer, die manuelle
  Ländereinstellung, SSH, Neustart und Zeitsynchronisation wurden geprüft.
- **4-GB-Box** — 3,8 GiB sichtbar. Der [Testbericht in Issue #1](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/issues/1#issuecomment-8164589784)
  bestätigt Kaltstart, Ethernet, SSH und drei erfolgreiche Durchläufe mit
  `memtester 3700M` auf der Preview. Das neue Erststartmenü wurde auf der
  2-GB-Box geprüft.

[Testergebnisse](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/blob/v1.0.2/docs/VALIDATION.md#ram-v102) · [Fehlerhilfe](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/blob/v1.0.2/docs/TROUBLESHOOTING.md)

<a id="download-dateien"></a>

## Downloads

Für die Offline-Vorbereitung speichere `install-t95-v1.0.2.sh` und
`T95-H616-AXP313A-Armbian-26.8.4-6.18.48-v1.0.2.img.xz` in einem Ordner.
Folge der [Anleitung zur Offline-Prüfung](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/blob/v1.0.2/docs/INSTALLATION.md#2-persönliche-sd-karte-erstellen).
`SHA256SUMS` enthält die Prüfsummen der sechs übrigen Dateien. Die beiden
Metadatendateien, U-Boot und der DTB dienen der Prüfung und Entwicklung.
Das Image enthält Bootloader und DTB bereits.
