<a id="öffentliche-testmatrix-stabil-getesteter-t95-stand"></a>

# ✅ Öffentliche Testmatrix: stabil getesteter T95-Stand

**Deutsch** | [English](VALIDATION.en.md)

**Wie weit reicht der Test?**

- **[RAM und Erststart in v1.0.2](#ram-v102)** · Das Release nutzt das auf beiden Varianten geprüfte Preview-Image. Für 2 und 4 GB gibt es Messwerte. Die neue Länderauswahl wurde auf der 2-GB-Box geprüft.
- **[Samba und USB](../server/samba-usb/docs/RESTORE-CHECKLIST.md)** · Der Referenzaufbau ist getestet. Für die neuere USB-Verwaltung ist ein exFAT-Stick teilweise geprüft. Ein Inhaltsvergleich und Tests mit mehreren Laufwerken stehen aus.
- **[Dashboard und Bluetooth](#dashboard-und-bluetooth)** · Getestete Schritte und offene Einzelprüfungen stehen getrennt in der Modulübersicht.
- **[Abnahme der Anleitung](#abnahme-der-installationsanleitung)** · Der vollständige Durchlauf auf einer separaten microSD und der Lesertest sind offen.

Die folgenden Hardware- und Modulprüfungen enthalten auch frühere Referenztests.

Diese Zusammenfassung enthält nur generische Prüfergebnisse. Rohe UART-Logs,
lokale IP- und MAC-Adressen, Routerdaten, SD-Backups und die Android-Forensik
bleiben außerhalb des öffentlichen Repositorys.

> [!NOTE]
> **Testergebnisse lesen:** „bestanden“ gilt für den beschriebenen Aufbau und Prüfumfang. Offene Neuinstallations- und Einzelprüfungen stehen weiter unten und werden dadurch nicht als erledigt gewertet.

<a id="hardware--und-startpfad"></a>

## 🔎 Hardware- und Startpfad

**Platinenabgleich bestanden** · `H616-T95MAX-AXP313A-V3.0`

| Test | Ergebnis am Referenzaufbau |
| --- | --- |
| FEL-Erkennung | ✅ bestanden · SoC als Allwinner H616 erkannt |
| TOC0 von microSD | ✅ bestanden · eigener Loader startet autonom von SD |
| DRAM | ✅ bestanden · U-Boot meldet 2048 MiB auf der 2-GB-Referenzbox |
| DRAM-Spannung in Linux-DTB | ✅ bestanden · AXP313A DCDC3 Minimum und Maximum jeweils 1.360.000 µV |
| AXP313/AC300 | ✅ bestanden · EPHY antwortet, Reset und Vorinitialisierung erfolgreich |
| Ext4-Bootskript | ✅ bestanden · Kernel und Initramfs von SD geladen |
| Linux-Userspace | ✅ bestanden · systemd und multi-user target erreicht |
| Endanwender-Start | ✅ bestanden · T95 startet aus dem ausgeschalteten Zustand von microSD |
| Sauberes Herunterfahren | ✅ bestanden · System kontrolliert beendet und erneut gestartet |
| Dateizugriff | ✅ bestanden · Dateien über den eingerichteten Serverpfad erreichbar |
| Ethernet | ✅ bestanden · `end0`, 100 Mbit/s Full Duplex |
| DHCP und SSH | ✅ bestanden · Lease und Armbian-Ersteinrichtung auf Ausgangsimage |
| Samba `T95-DATA` | ✅ bestanden · authentifizierte SMB2/SMB3-Freigabe auf der T95 |
| USB-Automount und Usershares | ✅ bestanden · dynamische Shares, sicherer Auswurf und Wiedereinstecken |
| VLC über SMB | ✅ bestanden · lokale Netzwerk-Wiedergabe geprüft |
| eMMC als ext4-Datenlaufwerk | ✅ bestanden · interner Speicher als Datenmedium nutzbar |
| Armbian-Boot von eMMC | **fehlgeschlagen** · SD bleibt der nachgewiesene Bootweg |
| Android-eMMC | **unverändert** · kein Lese- oder Schreibvorgang im Releaseweg |

Die UART-Aufzeichnung erfolgte mit einem externen
[RP2040-Zero-UART-Adapterprojekt](https://github.com/Web-Developer-DB/rp2040-zero-uart-adapter)
bei 3,3-V-TTL und 115200 Baud/8N1.

<a id="härtung-des-öffentlichen-images"></a>

## 🔒 Härtung des öffentlichen Images

Der Abgleich mit den privaten Quelldaten in der Tabelle stammt aus dem Audit
für v1.0.1. Die gesamte ext4-Partition von v1.0.2 stimmt bytegenau mit
v1.0.1 überein. Das generische Image wurde erneut ohne private Quelle geprüft.

| Offline-Prüfung | Ergebnis |
|---|---|
| Rootkonto | gesperrt; kein veröffentlichter Anfangshash |
| SSH-Hostkeys | im Image nicht vorhanden |
| SSH-Startreihenfolge | Schlüsselgenerierung vor `ssh.service` |
| Armbian-Erststart | spätere Hostkey-Neuerzeugung deaktiviert |
| Quell-Root-Hash | im vollständigen Rohimage nicht auffindbar |
| Drei Quellhostkey-Payloads | im vollständigen Rohimage nicht auffindbar |
| `machine-id` | leer |
| Ext4 | `e2fsck -fn` bestanden |

Das Ergebnis ist ein generisches, nicht direkt loginfähiges Image. Vor dem
Schreiben wird lokal ein eigener Passwort-Hash eingetragen; die dabei erzeugte
Kopie ist kein Release-Asset.

<a id="release-dateien"></a>

## 📦 Release-Dateien

SHA-256 der geprüften Dateien

- gehärtetes Rohimage, entpackt<br>`d755d622c180c05e9cedbe6f98d16e47f6787bbb9eab8f69d46be80255545570`
- v1.0.2 (`.img.xz`)<br>`f46e0913f95f0c177a4a6f4f6009dd1cf78a5857dd45f53b57cb2baafcac2914`
- `install-t95-v1.0.2.sh`<br>`f4ca72c4c507045278a1b32a90672f38f1df20c17b2e922413f1a81bc45a8367`
- T95 TOC0 / U-Boot<br>`07e6b02e0ec82fb4bd13a279476f41dd9fa2c1418e032804f12ca3cba40c6ec8`
- T95/Tanix-6.18-DTB<br>`b4b0b19d8287663f79efc59e50fc0a7408f7a5a0900d2cc162bfb8a72834857e`
- Armbian-Quellimage, XZ<br>`f08a37afef45bca2b2a727b2d5e48d1d7521ff533f7ebc0ec03f52ada677870c`

Der Loader beginnt bei Byte 8192. Die signierten ersten 40 KiB sind
unverändert. `SHA256SUMS` prüft die übrigen sechs der sieben Upload-Dateien.

<a id="dashboard-und-bluetooth"></a>

## 🧩 Dashboard und Bluetooth

**Geprüft und getestet, bestätigt am 17.10.2026.** Der Projektbetreiber hat
die dokumentierten Schritte für Bluetooth und Dashboard selbst geprüft und
als funktionsfähig bestätigt. Diese Rückmeldung ergänzt die automatisierten
Setup-Tests und die bisherigen Funktionsnachweise der Referenzinstallation.

- **Dokumentierte Dashboard-Schritte** · ✅ bestanden · Funktionsbestätigung des Projektbetreibers am 17.10.2026
- **Dokumentierte Bluetooth-Schritte** · ✅ bestanden · Funktionsbestätigung des Projektbetreibers am 17.10.2026
- **Setup-Installation, Rücknahme und Fehlerfälle in Testumgebung** · ✅ bestanden · 37 automatisierte Tests mit simuliertem APT/systemd/BlueZ; Stand 19.10.2026

**19.10.2026 — geänderte Audio-Rücknahme:** Konfigurationsarchive entstehen jetzt
vor APT; alte MPD-Konfiguration und gespeicherte Dienstzustände werden wiederhergestellt.
Automatisierte Fixtures prüfen dies einschließlich Fehlern und Wiederaufnahme.
Die Hardwarebestätigung vom 17.10.2026 gilt für das frühere Setup-Verhalten,
nicht für diese neue Rücknahme. Ihr eigener Hardwaredurchlauf ist noch offen.

**19.10.2026 — USB-Kurzhilfe im Dashboard:** Der Setup-Installer ersetzt die
wechselnden Armbian-Tipps in `/etc/update-motd.d/35-armbian-tips` durch eine
feste USB-Kurzhilfe. Die historischen Archivdateien bleiben als Referenz erhalten.
Bei vorhandenem `usb-eject` zeigt der vorhandene Tipps-Bereich Status-/Auswurfbefehl,
Freigabenamen, Geltung für alle Partitionen und die nötige Erfolgsmeldung vor
dem Abziehen. Die Anzeige läuft ohne Ausführung dieser Befehle. Fünf zusätzliche
Setup-Tests prüfen Ausgabe in beiden Sprachen, Zeilenbreite, fehlendes Werkzeug,
Ergänzung bestehender Installationen ohne APT, Sicherung, Rücknahme und
manuelle Änderungen. Der anschließend übermittelte T95-Screenshot bestätigt
die erste englische Kurzhilfe im Tipps-Bereich. Die danach ergänzte farbige
Gestaltung mit getrennten Beschreibungen und Befehlen ist automatisiert geprüft,
einschließlich 64 sichtbarer Terminalspalten und der Darstellung ohne Farben.
Der Projektbetreiber bestätigte anschließend am **19.10.2026**, dass der
aktualisierte Stand auf der T95 funktioniert, und gab ihn für `main` frei.
Das schließt die farbige Kurzhilfe ein; es ersetzt keine gesonderte Abnahme
der weiterhin offenen Dateisystemmatrix oder Audio-Rücknahme.

**09.11.2026 — microSD-Frühwarnung:** Der Projektbetreiber bestätigte die
farbige und bündige SD-Anzeige beim SSH-Login auf der T95. Ein Replay der beiden
bereitgestellten Kerneljournale ergab je Start null Treffer für `SD-I/O/MMC`
und `SD-ext4`. Die 46 Setup-Tests prüfen unter anderem die Gerätezuordnung,
fehlende Journalzugriffe, Zeitlimits, Warnfarben sowie Update und Rücknahme.
Die gelben und roten Treffer in der README-Beispielansicht sind simuliert.

Der [Samba-/USB-Audit](SAMBA_USB_AUDIT.md) hält separat bestätigte Fehlerpfade und
Dateisystemgrenzen fest. Die allgemeine USB-Abnahme ist keine Zertifizierung
jedes Dateisystems und sämtlicher Fehlerfälle.

Für folgende Einzelprüfungen liegt noch keine gesonderte Bestätigung vor:

- [ ] Vollständige Neuinstallation und Rücknahme auf einer separaten, frisch eingerichteten SD mit anschließendem Kaltstart.
- [ ] Gemeinsame Einrichtung beider Module über Menüpunkt `0` auf dieser separaten SD.
- [ ] Bei fehlendem Kopfhörer praktisch prüfen, dass MPD nicht auf einen anderen Audio-Ausgang ausweicht.

Für diese Prüfungen die funktionierende Produktiv-SD als Rückweg erhalten.
Die Rückmeldung enthält keine Angaben zu einer Ersatz-SD oder diesen
Einzelprüfungen; sie werden daher getrennt von den bestätigten Schritten geführt.

## 🔌 Neue Samba-/USB-Verwaltung — 19.10.2026

- **79 Samba-/USB-Tests mit simulierten Systemeffekten (20.10.2026)** · Bestanden; einschließlich Freigabedateien ohne Mountordner, gezielter USB-Übersicht und Zuordnung aktueller Statusvorgänge
- **37 Setup-Tests einschließlich USB-Dashboard-Hilfe** · Bestanden
- **udev-Regel: Syntax** · Bestanden
- **Paketmanifeste: 25 Samba- und 14 Dashboard-Einträge** · Bestanden
- **Alle acht Auditbefunde im Code bearbeitet** · Automatisiert abgesichert
- **Update einer vorhandenen T95-Einrichtung bei `aef4e9f`** · Auf Hardware bestätigt; siehe Teilabnahme unten
- **Bestehende feste Freigaben und Samba-Konfiguration nach Update** · Unverändert; Dateivergleich ohne Unterschiede
- **Bereits gemountetes exFAT-Laufwerk nach Update** · Freigabe erkannt; Rechteprüfung für Lesen/Schreiben positiv
- **exFAT-Auswurf mit Abschaltung und Wiederaufnahme nach Fehler** · Bei `52b6be1` auf T95 bestätigt; LED aus, Vorgang `powered-off`
- **exFAT nach Wiedereinstecken** · Neue diskseq, keine geerbte Sperre, automatisch gemountet und freigegeben
- **exFAT: tatsächliches Lesen/Schreiben über Samba** · Vom Projektbetreiber bestätigt; separater Inhalts-/Prüfsummenvergleich nicht protokolliert
- **Dateisystemmatrix, 20 ext4-Zyklen und Mehrgerätebetrieb** · Offen

**Teilabnahme am 19.10.2026, Revision `aef4e9f`:** Der Projektbetreiber hat
das Update auf der bereits eingerichteten T95 ausgeführt und die
Terminalausgaben zurückgemeldet. Alle 25 Modulprüfsummen waren korrekt; die
private Konfigurationssicherung wurde angelegt und `--update` endete mit
`Fertig. Bestehende Samba-Konfiguration erhalten.` Der anschließende Vergleich
mit der wiederhergestellten bisherigen Konfiguration zeigte keine Unterschiede.
Die beiden vorhandenen festen Freigaben (SD/Home-Verzeichnis und eMMC) blieben
damit erhalten. Automounter und Benutzerdienst meldeten `active`. Ein bereits
eingehängtes exFAT-Laufwerk erschien als Usershare; die Statusprüfung bestätigte
Lese-/Schreibrechte des eingerichteten Benutzers.

Diese Rückmeldung bestätigt weder eine neue USB-Ansteckfolge noch einen
tatsächlichen Datei- oder SMB-Clientzugriff. Samba-Anmeldung mit dem bisherigen
Passwort, Inhaltsvergleich, Auswurf, Wiederanstecken und Mehrgerätebetrieb
bleiben separat zu prüfen. Interne SD/eMMC- und ZRAM-Geräte wurden im Status
erwartungsgemäß als nicht von der USB-Verwaltung verwaltet eingeordnet.

**Anschließender exFAT-Auswurf bei `aef4e9f`: fehlgeschlagen.** Die übermittelte
Terminalausgabe meldet nach Beginn des Auswurfs `Path is not a directory` für
die noch vorhandene Usershare-Definition. Auch ohne offenes Samba-Fenster trat
der Fehler erneut auf. Die Statusabfrage brach ab, bevor Geräte und Protokoll
sichtbar wurden. Aus dieser Rückmeldung allein folgt keine Abziehfreigabe.

Der Fehler wurde mit entfernten Mountordnern und einer Samba-CLI-Simulation
reproduziert. Die Korrektur liest geprüfte gespeicherte Freigabedefinitionen
unabhängig vom existierenden Zielordner und zeigt Geräte/Vorgänge auch bei
fehlerhaften Definitionen weiter an. 15 zusätzliche Tests prüfen unter anderem
Bereinigung, Wiederaufnahme nach Update-Abgleich, mehrere Partitionen,
Nachbarlaufwerke, alle vier vorgesehenen Dateisysteme, Power-off sowie
Datei-/Verzeichnis-Sicherheitsprüfungen. Insgesamt bestehen 70 Modul- und 32
Setup-Tests bestanden für diese Korrektur.

**Hardware-Wiederholung am 19.10.2026, Revision `52b6be1`: bestanden für den
getesteten exFAT-Stick.** Das erneute `--update` prüfte alle 25 Moduldateien,
legte eine private Sicherung an und meldete erhaltene Samba-Konfiguration.
Der zuvor fehlgeschlagene Auswurf konnte mit dem bisherigen Freigabenamen
fortgesetzt werden. Er endete mit `USB-Datenträger kann entfernt werden.`;
der Status zeigte `powered-off`, keine verbleibende USB-Freigabe und einen
weiterhin aktiven Automounter. Der Projektbetreiber bestätigte die erloschene LED.
Nach Abziehen und Wiedereinstecken wechselte die diskseq von 13 auf 18; die
Auswurfsperre war aus, exFAT wurde wieder gemountet und als Usershare angeboten.
Lesen und Schreiben über Samba wurden anschließend ausdrücklich bestätigt.
Ein gesonderter Inhalts-/Prüfsummenvergleich wurde nicht übermittelt.

Der Status des älteren Vorgangs blieb nach dem Wiedereinstecken sichtbar.
Die Anzeige nannte deshalb zunächst die diskseq und unterschied aktuelle von
früheren Geräteverbindungen; drei zusätzliche Tests sicherten diese Zuordnung ab.

**Statusübersicht am 20.10.2026 überarbeitet:** Interne SD/eMMC- und ZRAM-Geräte
sowie Vorgänge früherer Verbindungen werden nun ausgeblendet. Aktuelle
USB-Prüf-/Mountfehler und fehlgeschlagene Auswürfe bleiben sichtbar. Die
Protokolle werden dabei nicht gelöscht. Sechs zusätzliche Tests prüfen beide
USB-Erkennungsquellen, zwei gleichzeitig angeschlossene Laufwerke, interne
Geräte, relevante Warnungen, alte Verbindungen/Bootkennungen und weiterhin
angeschlossene ausgehängte Laufwerke. Die Statusdarstellung selbst ist bisher
automatisiert geprüft. ext4/FAT32/NTFS,
20 ext4-Zyklen, Btrfs und Mehrgerätebetrieb sind durch diesen exFAT-Test nicht abgenommen.

Die frühere USB-Referenzabnahme bestätigt die damaligen Skripte. Die neue
Implementierung übernimmt diese Bestätigung nicht. [Audit und Testgrenzen](SAMBA_USB_AUDIT.md) ·
[Hardwarecheckliste](../server/samba-usb/docs/RESTORE-CHECKLIST.md).

<a id="optionale-weiterentwicklung"></a>

## 🔭 Optionale Weiterentwicklung

- zusätzliche USB-/SMB-Dauerlast, weitere Kaltstarts und Langzeitstabilität;
- WLAN, HDMI, weitere Audio-Ausgänge und Infrarot-Fernbedienung;
- dauerhafter Ersatz für `clk_ignore_unused nohz=off`;
- Kernel- oder Bootloader-Aktualisierungen.

Der dokumentierte Grundstand darf für die geprüfte Platine als **stabil
getesteter Home-Server-Release** bezeichnet werden. Die offenen Punkte sind
Erweiterungen und keine bekannten Fehler im abgenommenen Funktionsumfang.

<a id="ram-v102"></a>

## Hardwaretests für v1.0.2

Beide Tests verwendeten dasselbe Image wie das Release. U-Boot prüft bis zu 4 GiB.

| Box | RAM und Speichertest |
| --- | --- |
| 2 GB | Linux `MemTotal` · 2.020.604 kB<br>Device Tree · 2 GiB<br>`memtester` · `1400M 3` bestanden |
| 4 GB | Linux `MemTotal` · 4.013.584 kB<br>Device Tree · 4 GiB<br>`memtester` · `3700M 3` bestanden |

Der [Testbericht zur 4-GB-Box](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/issues/1#issuecomment-8164589784)
bestätigt außerdem Kaltstart, Ethernet und SSH mit dem ursprünglichen
Preview-Installer. Die neue Ländereinstellung wurde separat auf der 2-GB-Box getestet.

[Patch 0004 verstehen](CHANGES_FROM_ARMBIAN.md#change-ram) · [Zurück zur Anmeldung](INSTALLATION.md#4-erstes-ssh-login-und-normalen-benutzer-einrichten) · [Weiter mit Schritt 5](INSTALLATION.md#5-kernel-und-dtb-vor-updates-schützen)

## Manueller Erststart der 4-GB-Preview auf einer 2-GB-Box

**29.12.2026 · Bestanden auf einer T95 mit 2 GB RAM.** Der Test verwendete
den überarbeiteten [Preview-Installer](../tools/install-t95-4gib-preview.sh)
aus dem lokalen Projektordner mit `--local` und dem unveränderten Archiv
`v1.0.2-4gib-preview.1`. Die Werte zur 4-GB-Variante stammen aus dem separaten Test in Issue #1.

| Prüfschritt | Beobachtung |
| --- | --- |
| microSD vorbereiten | Die englischen Eingabeaufforderungen führten durch Passwortvergabe und Kartenauswahl. Schreiben und vollständige Rückleseprüfung waren erfolgreich. |
| Erstes SSH-Login | Die manuelle Auswahl begann ohne Frage zur automatischen Standortbestimmung. Deutschland, `Europe/Berlin` und `de_DE.UTF-8` ließen sich auswählen. Die Einrichtung endete ohne Hänger. |
| Erneute Anmeldung nach Neustart | Der normale Benutzer konnte sich per SSH anmelden. `locale` zeigte `de_DE.UTF-8`, die Zeitzone blieb `Europe/Berlin` und `free -h` meldete 1,9 GiB RAM. |
| Paketstatus | Die vor dem Neustart manuell gesetzten Sperren für `linux-image-current-sunxi64` und `linux-dtb-current-sunxi64` blieben erhalten. |

**Zeitsynchronisation nach Neustart bestanden.** In der ersten Minute war
NTP bereits aktiv. Bei der Nachkontrolle rund drei Minuten später meldete
`timedatectl` sowohl `System clock synchronized: yes` als auch
`NTP service: active`. Die Zeitzone blieb `Europe/Berlin`.

<a id="abnahme-der-installationsanleitung"></a>

## ✅ Abnahme der Installationsanleitung

**Offen.** Der vollständige Durchlauf der [Installation](INSTALLATION.md) auf einer separaten SD steht aus. Die Hardware- und Modultests oben belegen jeweils einzelne Funktionen.

### Lesertest für beide Zielgruppen

Mit der [README](../README.md) beginnen. Sprache, Bildschirmgröße, Abzweigungen, Rückfragen und Stellen mit unnötigem Zurückblättern protokollieren. Keine persönlichen Zugangsdaten erfassen.

- [ ] **Erster Besuch am Handy.** Eine Person ohne Projektkenntnisse findet Platinenfoto, Abbruchkriterium, Löschziel und Einstieg. Einen unbekannten Aufdruck als Fallbeispiel vorlegen. Die Person hält vor der Installation an.
- [ ] **Schnellinstallation.** Auf einer passenden Box endet der Pflichtweg nach fünf Schritten. Die Person unterscheidet Router- und T95-IP, meldet sich mit dem neuen Konto an und prüft Kernelversion und beide Paketsperren. Sie erkennt, dass sie hier aufhören kann.
- [ ] **Technische Vertiefung.** Eine zweite Person erklärt den Grund der Paketsperren, findet den Nachweis für die 4-GB-Box und nennt den Testumfang des neuen Erststartmenüs. Sie kehrt direkt zu ihrem Installationsschritt zurück.
- [ ] **Optionen.** Für Samba zwischen Erstinstallation und Update wählen, den Speicherort von `T95-DATA` bestimmen und eine selbst geschriebene Testdatei erneut öffnen. Unabhängig davon den Weg zu Bluetooth ohne Samba finden.

[Zur praktischen Prüfung auf der Ersatzkarte](#sd-test)

### Frühere Dokumentationsprüfung

**Dokumentationsprüfung am 17.10.2026:**

- **Relative Links, Bilder und Sprachverweise in allen 65 Markdown-Dokumenten** · bestanden; bisherige Anker der bearbeiteten Dokumente erhalten
- **Ausführbare Bash-Beispiele und die 21 Shellskripte** · 338 Beispielblöcke und 21 Skripte bestehen `bash -n`
- **Vorhandene Setup-Tests** · 16 bestanden; simuliertes APT/systemd/BlueZ
- **Samba-/Dashboard-Manifeste** · alle 34 Einträge stimmen; geänderte Dokumentationswerte aktualisiert
- **Backup-Beispiele direkt aus beiden Anleitungen** · 22 Prüfungen in temporären Verzeichnissen bestanden
- **Lokale Markdown-Vorschau bei 1280 und 390 Pixel Fensterbreite** · beide Sprachen geprüft; Schnellnavigation ohne Scrollen sichtbar; Hardware-/Kernel-Warnung getrennt und direkt nacheinander; Originalfoto 320 Pixel; keine überbreiten Seiten

Die Backup-Prüfungen erfassen portable Prüfsummenerzeugung, unveränderte und
verschobene Archive, alte absolute Prüfsummenpfade nach dem Verschieben sowie
eine beschädigte ausgewählte Kopie bei weiterhin korrektem Original.
Fehlende, leere oder ungültige Prüfsummen, fehlende Archive, ungültige zstd-Daten
und eine nachträglich andere Dateiauswahl werden abgewiesen. Der Schreibblock
wurde ausschließlich auf Ablehnung nach fehlgeschlagener Prüfung getestet;
privilegierte Befehle waren durch Testfunktionen ersetzt. Es gab keine echten
Datenträger-, Formatierungs-, Installations- oder Dienständerungen am Entwicklungs-PC.
Die korrigierte Kompressionsoption lautet `zstd --check`.

Diese Ergebnisse betreffen Dokumentation und Testumgebung. Die frühere
Hardwarebestätigung des Projektbetreibers für Dashboard/Bluetooth steht separat
oben. Ein vollständiger Durchlauf auf einer separaten SD bleibt offen.

Die ergänzte Ubuntu-Netzwerksuche wurde auf Befehlsoptionen, Bash-Syntax,
Verweise und Darstellung geprüft; ein echter Heimnetz-Scan wurde dabei nicht ausgeführt.

<a id="sd-test"></a>

### Praktische Prüfung auf einer separaten microSD

Ein Prüfer mit grundlegenden Terminal-/SSH-Kenntnissen soll der
[Installation](INSTALLATION.md) ohne zusätzliche mündliche Anleitung folgen.
Die funktionierende Produktiv-SD bleibt als Rückweg erhalten.

- [ ] Exakten Boardaufdruck, Datum, Prüfer und Image-Version festhalten.
- [ ] Linux-PC vorbereiten; Quellstände und SD-Ziel ohne Hilfe erkennen.
- [ ] Download/Prüfung, Passwort-Personalisierung und verifiziertes SD-Schreiben abschließen.
- [ ] Nach dem Kaltstart die IPv4-Adresse der T95 ermitteln, als `root` anmelden und Armbian einrichten.
- [ ] Als normaler Benutzer erneut anmelden; `sudo`, Kernelversion und beide Holds prüfen.
- [ ] Nach Schritt 5 das Grundsystem als fertig erkennen.

**Optional und je nach Einsatzzweck getrennt prüfen**

- [ ] Optionaler Backup-Weg: Grundsystem-Backup erstellen und Archiv/Prüfsumme prüfen.
- [ ] Samba mit ausdrücklich gewähltem SD-Pfad installieren; feste Freigabe ohne USB prüfen.
- [ ] Testdatei vom Client schreiben und lesen; Samba-Passwort richtig zuordnen.
- [ ] USB anschließen, dynamische Freigabe prüfen, sicher auswerfen, erneut anschließen und zugreifen.
- [ ] Sauber herunterfahren, kalt starten und SSH/Dateizugriff erneut prüfen.
- [ ] Optionaler Backup-Weg: Konfiguriertes SD-Backup erstellen; Wiederherstellung auf Ersatzkarte und Boot separat prüfen.
- [ ] Optionaler Player: neuen Erstdatei-Durchlauf mit SCP zum tatsächlichen Musikordner, Kopfhörerausgang, Pause und Stopp prüfen.

Ergebnis, tatsächlich verwendete Karten-/Clienttypen und Abweichungen ohne
private Zugangsdaten protokollieren. Ungeprüfte Punkte bleiben offen; eine
Prüfsummen- oder Syntaxprüfung zählt nicht als Hardwareabnahme. Die bestätigten
Dashboard-/Bluetooth-Schritte und ihre offenen Einzelprüfungen stehen unter
[Dashboard und Bluetooth](#dashboard-und-bluetooth). Die
[Setup-Prüfanleitung](../server/setup/README.md#prüfen-vor-veröffentlichung)
beschreibt die automatisierten Prüfungen.
