# T95 TV-Box → Armbian Home-Server

**Deutsch** · [English](README.en.md) · [v1.0.2](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/releases/tag/v1.0.2)

Armbian startet von microSD. Vom PC aus verwaltest du die T95 per SSH im Heimnetz. Optional teilst du Dateien über Samba und spielst Musik über Bluetooth ab.

> [!IMPORTANT]
> **Passt deine Box?** Vor dem Öffnen den Strom trennen. Vergleiche den Aufdruck mit dem [Platinenfoto](#hardware-fotos).
> Geprüft ist nur `H616-T95MAX-AXP313A-V3.0` mit 2 oder 4 GB RAM.
> Bei abweichendem oder unklarem Aufdruck [hier anhalten](docs/HARDWARE_IDENTIFICATION.md).
> **Beim Schreiben wird das gewählte USB-Medium gelöscht.**

**[🚀 Grundsystem in 5 Schritten einrichten](docs/INSTALLATION.md)**

[Voraussetzungen und Ablauf](#home-server-installieren) · [Erweiterungen](#optionale-erweiterungen) · [Alltag](docs/DAILY_USE.md) · [Hilfe](docs/TROUBLESHOOTING.md) · [Technik](docs/TECHNICAL_REFERENCE.md) · [Testergebnisse](docs/VALIDATION.md#ram-v102)

<a id="-einblick-in-das-ssh-dashboard"></a>

## 🖥️ Die T95 im Betrieb

<p align="center">
  <a href="docs/images/t95-sd-dashboard-example.png"><img src="docs/images/t95-sd-dashboard-example.png" alt="SSH-Dashboard beim Neustarttest mit SD-Schreibmenge, Fehlerzählern, Laufwerken und USB-Hilfe" width="720"></a>
</p>

Das optionale [SSH-Dashboard](docs/SSH_DASHBOARD.md) zeigt beim Anmelden die CPU-Temperatur, den freien Platz und die Schreibmenge der microSD. Das Beispiel stammt aus dem Neustarttest mit USB-Kurzhilfe. **Zum Vergrößern auf ein Bild klicken.**

<details>
<summary>Was bedeuten die SD-Werte und die USB-Hinweise?</summary>

Bei jeder SSH-Anmeldung zeigt `SD-Writes` die Schreibmenge der System-microSD
seit dem Start. `SD-Total` zeigt die erfasste Schreibmenge der ext4-Systempartition
über Neustarts hinweg. Beide Werte erscheinen automatisch in MB, GB oder TB.
Das Dashboard zeigt auch protokollierte SD-Fehler und freien Laufwerksplatz.
Mit der Samba-/USB-Erweiterung stehen unter **Tips** die Befehle
`sudo usb-eject --status` für die Freigaben und `sudo usb-eject "NAME"` zum Auswerfen.

[Dashboard einrichten](docs/SSH_DASHBOARD.md)

</details>

### Dateien teilen und Musik hören

**Samba macht die T95 zum Dateiserver.** Mit dem Armbian-Grundsystem bindest du USB-Sticks und USB-Festplatten von Hand im Terminal ein. Das Samba-Setup installiert und aktiviert zusätzlich den USB-Automount mit einem Freigabeskript. Sobald du ein Laufwerk mit unterstütztem Dateisystem einsteckst, bindet der Dienst es automatisch ein und das Skript legt eine eigene Samba-Freigabe an. Danach kannst du vom PC oder Handy im Heimnetz auf die Dateien zugreifen. [Samba und USB-Automount einrichten](server/samba-usb/README.md)

Der Bluetooth-Player spielt deine Musik über Kopfhörer oder Lautsprecher ab. [Bluetooth-Player einrichten](server/bluetooth/README.md)

<p align="center">
  <a href="docs/images/t95-samba-usb-demo.png"><img src="docs/images/t95-samba-usb-demo.png" alt="Testausgabe von usb-eject mit der exFAT-Freigabe MEDIA und der Bestätigung zum sicheren Abziehen" width="398"></a>
  <a href="docs/images/t95-bluetooth-demo.png"><img src="docs/images/t95-bluetooth-demo.png" alt="Testausgabe des Bluetooth-Players mit aktivem Musikdienst und Kopfhörern als MPD-Ausgang" width="398"></a>
</p>

*Die beiden Demos zeigen gekürzte Terminalausgaben aus Tests mit simulierten Geräten. Freigabename und Bluetooth-Adresse sind Beispiele.*

<a id="home-server-installieren"></a>

<a id="-so-richtest-du-den-server-ein"></a>

## 🚀 Server einrichten

Du brauchst einen Linux-PC mit Internet und mindestens 6 GB freiem Speicher, einen USB-Kartenleser, eine microSD und ein LAN-Kabel zum Router.
**Das gewählte USB-Medium wird gelöscht.** Die interne eMMC bleibt unverändert.

1. [Platine, Kartenleser und PC prüfen](docs/INSTALLATION.md#1-hardware-und-pc-vorbereiten)
2. [Persönliche microSD erstellen](docs/INSTALLATION.md#2-persönliche-sd-karte-erstellen)
3. [Box starten und ihre IP finden](docs/INSTALLATION.md#3-box-starten-und-netzwerkadresse-finden)
4. [Per SSH anmelden und Benutzer anlegen](docs/INSTALLATION.md#4-erstes-ssh-login-und-normalen-benutzer-einrichten)
5. [Kernel und DTB vor Updates sperren](docs/INSTALLATION.md#5-kernel-und-dtb-vor-updates-schützen)

**Nach Schritt 5 ist das Grundsystem fertig.** Lass beide Pakete im normalen Betrieb gesperrt. Jetzt kannst du Updates installieren und bei Bedarf [Samba, Dashboard oder Bluetooth einrichten](#optionale-erweiterungen).

<details>
<summary>Warum ist Schritt 5 nötig?</summary>

Der Kernel steuert die Hardware. Das DTB beschreibt ihm die Bauteile der Platine. Eine andere Version kann verhindern, dass die T95 startet oder über LAN erreichbar ist.
[So prüfst du beide Paketsperren](docs/INSTALLATION.md#5-kernel-und-dtb-vor-updates-schützen). Für ein gezieltes Update gilt das [Release-Handbuch](docs/RELEASE.md#den-geprüften-kernel-dtb-stand-schützen).

</details>

<details>
<summary>Was brauche ich am PC? Geht es auch unter Windows?</summary>

Verwende möglichst natives Linux mit Bash. Halte auch das passende Netzteil und ein Ethernet-Kabel bereit.
In `/tmp` müssen etwa 1,6 GB verfügbar sein. Der englische Installer
erkennt wechselbare USB-Datenträger mit `/dev/sdX`, `TRAN=usb`, `RM=1` und `TYPE=disk`.
Unter Windows muss der Leser in WSL2 so erscheinen. Der Installer erstellt eine persönliche Kopie mit deinem Passwort. Beim ersten Anmelden wählst du Land, Zeitzone und Sprache. [Voraussetzungen prüfen](docs/INSTALLATION.md#1-hardware-und-pc-vorbereiten).

</details>

### Die T95 im Heimnetz

Verbinde die Box per LAN-Kabel mit dem Router. Für die [Anmeldung per SSH](docs/INSTALLATION.md#4-erstes-ssh-login-und-normalen-benutzer-einrichten) brauchst du die IP-Adresse der T95. Die [Aufnahme einer SSH-Sitzung](docs/TECHNICAL_REFERENCE.md#beispiel-einer-erfolgreichen-ssh-sitzung) zeigt Armbian mit anonymisierten Netzwerkdaten.

<p align="center">
  <a href="docs/images/t95-network-overview-de.svg"><img src="docs/images/t95-network-overview-de.svg" alt="Die T95 bootet von microSD und ist per Ethernet mit dem Router verbunden. PC und Mobilgerät nutzen SSH und Samba. USB-Speicher ist optional." width="380"></a>
  <a href="docs/images/t95-ssh-status-redacted.png"><img src="docs/images/t95-ssh-status-redacted.png" alt="Anonymisierte Armbian-Anmeldung mit Kernelversion, Netzwerk, Temperatur und Speicherauslastung" width="415"></a>
</p>

<a id="hardware-fotos"></a>

## 📷 Hardware-Fotos

Box vor dem Öffnen vollständig von der Stromversorgung trennen.
**Gesuchter Aufdruck: `H616-T95MAX-AXP313A-V3.0`**, auf der Anschlussseite
oberhalb des Kühlkörpers. Vergleiche ihn mit deiner Platine. Der Gehäusename genügt nicht.

<p>
  <a href="docs/images/t95-board-connectors.jpg"><img src="docs/images/t95-board-connectors.jpg" alt="Unverändertes Originalfoto der Anschlussseite; Platinenaufdruck oberhalb des Kühlkörpers" width="320" align="top"></a>
  <a href="docs/images/t95-board-identification.png"><img src="docs/images/t95-board-identification.png" alt="KI-unterstützter Detailausschnitt: Platinenaufdruck H616-T95MAX-AXP313A-V3.0 mit Rahmen und Pfeil markiert" width="480" align="top"></a>
</p>

**Bilder anklicken und vergrößern.** Die KI-unterstützte Detailansicht markiert
den Platinenaufdruck. Für den Hardwareabgleich ist das unveränderte Originalfoto maßgeblich.

<details>
<summary>📷 Weitere Hardwarefotos anzeigen</summary>

<p>
  <a href="docs/images/t95-board-memory.jpg"><img src="docs/images/t95-board-memory.jpg" alt="Original: Speicherbausteine auf der Rückseite" width="200"></a>
  <a href="docs/images/t95-box-top.jpg"><img src="docs/images/t95-box-top.jpg" alt="T95-Gehäuse von oben" width="200"></a>
  <a href="docs/images/t95-case-bottom-redacted.jpg"><img src="docs/images/t95-case-bottom-redacted.jpg" alt="Gehäuseunterseite mit abgedecktem individuellen Aufkleber" width="200"></a>
</p>

Die Originalfotos lassen sich vergrößern. EXIF-/GPS-Daten sind entfernt;
individuelle Aufkleber sind abgedeckt.

</details>

> [!WARNING]
> **Nur die Platine `H616-T95MAX-AXP313A-V3.0` ist für dieses Image geprüft.**
> Bei anderer oder unbekannter Platine halte hier an und nutze die
> [Hardwareidentifikation](docs/HARDWARE_IDENTIFICATION.md) und den [Entwicklerpfad](docs/PORTING.md).

**Aufdruck stimmt überein?** [Weiter mit der PC-Vorbereitung](docs/INSTALLATION.md#1-hardware-und-pc-vorbereiten).

<a id="optionale-erweiterungen"></a>
<a id="alltag"></a>
<a id="-was-kann-der-heimserver"></a>

## 🧭 Anleitungen und Hilfe

**Schon gestartet?** [T95 unter Ubuntu finden](docs/INSTALLATION.md#ubuntu-t95-direkt-suchen) · [Router unter Windows öffnen](docs/INSTALLATION.md#windows-router-oeffnen) · [Erneut anmelden oder herunterfahren](docs/DAILY_USE.md) · [Problem lösen](docs/TROUBLESHOOTING.md)

Nach Schritt 5 kannst du frei wählen.

- **[Samba und USB](server/samba-usb/README.md)** – Dateien im Heimnetz teilen, unterstützte USB-Laufwerke automatisch einbinden und freigeben. Die feste Freigabe `T95-DATA` liegt beim empfohlenen Aufbau auf der System-SD. [USB-Laufwerke sicher auswerfen](server/samba-usb/README.md#usb-sicher-auswerfen)
- **[SSH-Dashboard](docs/SSH_DASHBOARD.md)** – SD-Schreibmenge, freien Platz und protokollierte Fehler beim Anmelden sehen.
- **[Bluetooth-Musikplayer](server/bluetooth/README.md)** – [Kopfhörer koppeln](docs/BLUETOOTH_CHEATSHEET.md#neue-kopfhörer-zum-ersten-mal-verbinden) und [eigene Musik abspielen](docs/MUSIKPLAYER_CHEATSHEET.md).
- **[Dashboard und Bluetooth zusammen](server/setup/README.md)** – Beide über ein Menü installieren. Samba hat eine eigene Anleitung.
- **[SD sichern oder wiederherstellen](docs/BACKUP.md)** – Platz für die gesamte Karte einplanen. USB- und eMMC-Daten separat sichern.
- **[eMMC als Datenlaufwerk verstehen](docs/TECHNICAL_REFERENCE.md#emmc-als-internes-datenlaufwerk)** – Aufbau und Messwerte der Referenzbox. Die Einrichtung erfordert eine eigene Sicherung, Partitionierung und Einbindung.

<a id="weitere-anwendungen-installieren"></a>

Zusätzliche ARM64-Anwendungen findest du im [Armbian-Software-Katalog](https://docs.armbian.com/software/). Über [`armbian-config`](https://docs.armbian.com/config/) wählst du weitere Software aus. Die Kernel- und DTB-Sperren bleiben aktiv.

<a id="was-funktioniert"></a>
## ✅ Was funktioniert?

| Funktion | Stand |
| --- | --- |
| microSD-Boot, Ethernet, SSH und Herunterfahren | ✅ Getestet |
| Samba, USB-Laufwerke und VLC über SMB | Optional · Referenzaufbau getestet, neue USB-Verwaltung teilweise geprüft |
| SSH-Dashboard und Bluetooth-Musikplayer | ✅ Getestet; optionale Einrichtung |
| eMMC als Datenlaufwerk | ✅ Getestet; eigene Vorbereitung nötig |
| Armbian von eMMC starten | 🚫 Nicht unterstützt; microSD verwenden |
| WLAN, HDMI als Serverfunktion, Infrarot | ❔ Nicht geprüft |

Für die neue USB-Verwaltung sind Lesen und Schreiben über Samba, Auswerfen und
Wiedereinstecken eines exFAT-Sticks auf der T95 bestätigt. Weitere Dateisystem-
und Mehrgerätetests sind offen. [Prüfstand](docs/SAMBA_USB_AUDIT.md)

Referenzsystem: Armbian 26.8.4, Debian 13 und Kernel `6.18.48-current-sunxi64`.
Ethernet erreicht 100 Mbit/s, gemessen etwa 11–12 MB/s. [Testnachweise](docs/VALIDATION.md)

Die RAM-Erkennung ist für [2 und 4 GB belegt](docs/VALIDATION.md#ram-v102). Den neuen Erststartdialog hat das Projekt auf der 2-GB-Box geprüft. Der [vollständige Durchlauf der Anleitung](docs/VALIDATION.md#abnahme-der-installationsanleitung) steht noch aus.

<details>
<summary>Welche Version gehört auf den PC und welche auf die T95?</summary>

<a id="quellstände"></a>

## 🛠️ Quellstände

| Bestandteil | Verwendeter Stand |
| --- | --- |
| 2 und 4 GB RAM | [Release `v1.0.2`](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/releases/tag/v1.0.2) |
| Englischer Installer | `install-t95-v1.0.2.sh` enthält die Hilfsskripte vom Tag `v1.0.2` |
| Dokumentation und optionale Servermodule | `main` |
| Lokaler Checkout für Servermodule auf der T95 | `main`; siehe [Setup-Anleitung](server/setup/README.md#lokaler-checkout) |

Lade das Basisimage als Release-Asset. Der Stand der PC-Werkzeuge ist an das Release gebunden. Die Servermodule auf der T95 folgen `main` und können sich nach dem Release ändern. Verwende die Befehle der jeweiligen Anleitung und halte die Quellstände getrennt.

</details>

<a id="dokumentation-und-entwicklerpfad"></a>

## 📚 Dokumentation und Entwicklerpfad

| Aufgabe | Einstieg |
| --- | --- |
| Hardwarestand und Änderungen verstehen | [Technische Referenz](docs/TECHNICAL_REFERENCE.md), [Armbian-Änderungen](docs/CHANGES_FROM_ARMBIAN.md) |
| Release, Layout und bewusstes Kernelupdate prüfen | [Release-Handbuch](docs/RELEASE.md) |
| Andere H616-Platine untersuchen | [Portierung](docs/PORTING.md), [UART](docs/UART_BRINGUP.md), [Bootdiagnose](docs/BOOT_TROUBLESHOOTING.md) |
| Image bauen oder veröffentlichen | [Buildkette](build/README.md), [Veröffentlichung](docs/PUBLISHING.md), [Release-Text](docs/GITHUB_RELEASE_NOTES.md) |

UART ist für Portierung und frühe Bootfehler der Diagnoseweg. Vor diesen
Arbeiten einen **3,3-V-TTL-Adapter** vorbereiten; niemals 5-V-TTL oder RS-232
anschließen. Hardwaredetails und sichere Verdrahtung stehen im Entwicklerpfad.

<a id="projekt-und-grenzen"></a>

## ℹ️ Projekt und Grenzen

Ausgangspunkt dieses privaten Projekts war eine als BadBox-belastet oder
-verdächtig eingestufte Android-Installation. Der SD-Umbau verwendet dieses
Android-System nicht als Betriebssystem oder Vertrauensquelle. Er bereinigt
oder entfernt die Android-eMMC nicht automatisch.

Persönliche Images, Backups, Zugangsdaten und rohe Diagnoseaufzeichnungen
bleiben privat. Ein SD-Backup erfasst keine separaten USB-/eMMC-Daten.
Die [Testmatrix](docs/VALIDATION.md#dashboard-und-bluetooth) enthält auch die Nachweise für Dashboard und Bluetooth.

<a id="lizenz"></a>

## 📄 Lizenz

Für das Repository ist noch keine eigene Lizenz festgelegt. Vor einer
Weiterveröffentlichung sind Projektlizenz und übernommene Upstream-Lizenzen
zu prüfen; die vorhandenen Armbian-Lizenzhinweise bleiben erhalten.

<details>
<summary>🔗 Links zu früheren Abschnitten</summary>

<a id="schnellinstallation-dashboard-und-bluetooth"></a><a id="ssh-anmeldedashboard"></a><a id="bluetooth-musikplayer"></a>

[Zusatzmodule](server/setup/README.md)

<a id="vor-der-portierung-uart-ist-erforderlich"></a><a id="uart-diagnose-mit-rp2040-zero"></a>

[Porting / UART](docs/PORTING.md)

<a id="inhaltsübersicht"></a><a id="ein-skript-start"></a><a id="technische-detailreferenz-image-personalisierung-und-sd-schreiben"></a><a id="projektstruktur"></a><a id="reproduzierbarer-build-und-release"></a>

[Entwicklerreferenz](build/README.md)

<a id="projektziel"></a><a id="4-t95-starten-und-per-ssh-anmelden"></a><a id="armbian-standard-und-t95-anpassungen"></a><a id="geprüfte-hardware-und-software"></a><a id="nachgewiesener-stand"></a><a id="emmc-als-internes-datenlaufwerk"></a><a id="leistung-und-verschleiß"></a><a id="bootstrategie"></a><a id="beispiel-einer-erfolgreichen-ssh-sitzung"></a><a id="ssh-statusansicht"></a><a id="sicherheitsgrenzen"></a>

[Technische Referenz](docs/TECHNICAL_REFERENCE.md)

<a id="endanwender-schnellstart"></a><a id="pflichtschritt-nach-dem-ersten-ssh-login-kernel-und-dtb-einfrieren"></a><a id="voraussetzungen"></a><a id="1-arbeitsordner-einrichten-und-release-laden"></a><a id="2-lokale-image-kopie-mit-eigenem-passwort-erzeugen"></a><a id="3-sd-karte-ermitteln-und-image-schreiben"></a><a id="5-kernel-und-dtb-vor-updates-schützen"></a><a id="ausführungsumgebung-linux-oder-wsl2"></a><a id="warum-natives-linux-bevorzugt-wird"></a><a id="wenn-windows-trotzdem-verwendet-wird"></a><a id="1-release-dateien-prüfen"></a><a id="2-werkzeuge-lokal-klonen-und-image-personalisieren"></a><a id="3-sd-karte-eindeutig-bestimmen"></a><a id="4-persönliches-image-schreiben"></a><a id="5-kaltstart-und-ersteinrichtung"></a><a id="kernel--und-dtb-schutz"></a>

[Installation](docs/INSTALLATION.md)

<a id="optional-danach-samba-dateiserver-und-usb-automount-einrichten"></a><a id="6-optional-dateien-über-usbsamba-freigeben"></a><a id="samba--und-usb-dateiserver"></a>

[Samba / USB](server/samba-usb/README.md)

<a id="7-backup-erstellen"></a><a id="sd-backup-und-wiederherstellung"></a>

[Backup](docs/BACKUP.md)

<a id="optionale-weiterentwicklung"></a>

[Testmatrix](docs/VALIDATION.md)

</details>
