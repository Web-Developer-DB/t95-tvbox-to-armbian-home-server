<a id="hilfe-bei-installations--und-alltagsproblemen"></a>

# 🛟 Hilfe bei Installations- und Alltagsproblemen

**Deutsch** | [English](TROUBLESHOOTING.en.md)

Suche das sichtbare Symptom. Prüfe jeweils zuerst die einfachen Ursachen;
ändere nur eine Sache gleichzeitig. Bei abweichender oder unbekannter
Platine nicht mit dem T95-Image weiterarbeiten: [Hardware prüfen](HARDWARE_IDENTIFICATION.md).

[Alltag](DAILY_USE.md) · [Zur Installation](INSTALLATION.md) · [Startseite](../README.md)

**Meldung vom englischen Installer?** [Text nachschlagen und an der richtigen Stelle weitermachen](#installer-meldungen).

| Symptom | Einstieg |
| --- | --- |
| 🛠️ Werkzeug fehlt oder Download bricht ab | [PC-Vorbereitung](#werkzeug-fehlt) |
| 💾 Kartenleser erscheint nicht in der Auswahl | [SD-Erkennung](#sd-karte-wird-nicht-erkannt) |
| 🌐 Box hat keine Adresse im Router | [Netzwerk und Start](#keine-ip-adresse) |
| 🔑 SSH meldet Timeout, Ablehnung oder Schlüsselwarnung | [SSH-Zugang](#ssh-anmeldung-scheitert) |
| 🔒 Kernelversion oder Paketsperren passen nicht | [Kernelstand](#kernelstand-weicht-ab) |
| 📂 Freigabe fehlt oder Passwort wird abgelehnt | [Samba](#freigabe-fehlt-oder-zugriff-wird-abgelehnt) |
| 🔌 USB-Laufwerk fehlt oder lässt sich nicht auswerfen | [USB](#usb-laufwerk-fehlt-oder-ist-belegt) |
| 🧩 Dashboard oder Bluetooth funktioniert nicht | [Zusatzmodule](#dashboard-oder-bluetooth-funktioniert-nicht) |

<a id="installer-meldungen"></a>

## Meldungen des SD-Installers

**Linux-PC** · Vergleiche die Ausgabe mit diesen Meldungen.

- `Missing tool:` – Ein Programm fehlt. [Pakete und Werkzeuge prüfen](#werkzeug-fehlt).
- `No removable USB disk found. Connect a USB card reader and try again.` – Kein passendes USB-Gerät erkannt. [Kartenleser prüfen](#sd-karte-wird-nicht-erkannt).
- `No matching target confirmed. No card written.` – Die Auswahl wurde abgebrochen oder der Gerätename passt nicht. [Karte erneut identifizieren](#sd-karte-wird-nicht-erkannt).
- `SD card written, read back and verified.` – Die Karte ist bereit. [Box mit der SD starten](INSTALLATION.md#3-box-starten-und-netzwerkadresse-finden).

<a id="keine-karte-geschrieben"></a>

### Nur die Datei wurde vorbereitet

`Preparation complete. No card written.` bedeutet, dass der Installer die persönliche Kopie vorbereitet und vor dem Schreiben beendet hat.

1. [Installer erneut starten](INSTALLATION.md#2-persönliche-sd-karte-erstellen). Bei der Frage `Reuse your private copy with its existing password? [Y/n]` übernimmt **Enter** die geprüfte Kopie mit ihrem bisherigen Passwort.
2. Bei `Write the microSD now? [y/N]` **Y** eingeben und Enter drücken. **Das ausgewählte USB-Medium wird gelöscht.** Größe, Modell und Seriennummer prüfen. Bei Unsicherheit ohne Gerätepfad mit Enter abbrechen.
3. Erst nach erfolgreicher Rückleseprüfung mit [Schritt 3](INSTALLATION.md#3-box-starten-und-netzwerkadresse-finden) fortfahren.

<a id="werkzeug-fehlt"></a>

## 🛠️ Werkzeug fehlt

**Linux-PC · normaler Benutzer mit `sudo`.** Bei `Missing tool: ...` zuerst
die [PC-Pakete installieren](INSTALLATION.md#1-hardware-und-pc-vorbereiten).
`debugfs`/`e2fsck` gehören zu `e2fsprogs`, `partprobe` zu `parted`.
Führe Bash-Blöcke in Bash aus; PowerShell versteht sie nicht.

Bei einem Downloadfehler Internetzugang und freien Speicher prüfen. Bei
einer fehlgeschlagenen SHA-256-Prüfung nicht schreiben. Starte den empfohlenen
Installer erneut im selben Arbeitsordner: Er prüft vorhandene Dateien,
bewahrt ungültige Dateien unter einem anderen Namen und lädt neu.
Fehlermeldungen zum TLS-Zertifikat nicht mit `curl -k` umgehen.

**Ergebnis:** Alle Werkzeuge sind vorhanden und das Image besteht die
Prüfsummenprüfung. Danach den abgebrochenen Installationsweg fortsetzen.

<a id="sd-karte-wird-nicht-erkannt"></a>

## 💾 SD-Karte wird nicht erkannt

**Auf dem Linux-PC, normaler Benutzer; `sudo` wo angegeben:**

```bash
lsblk -b -o NAME,SIZE,MODEL,SERIAL,TRAN,RM,TYPE,MOUNTPOINTS
```

Der Installer akzeptiert nur das vollständige USB-Gerät, etwa `/dev/sdb`,
mit `TRAN=usb`, `RM=1` und `TYPE=disk`. Eine Partition wie `/dev/sdb1` ist
kein Ziel. `/dev/sdX` ist ein Platzhalter und kein tatsächlicher Gerätename.

1. Kartenleser neu anschließen und die Ausgabe erneut prüfen.
2. Falls möglich einen anderen USB-Port oder USB-Kartenleser verwenden.
3. Ein interner Leser mit `/dev/mmcblk*` oder ein Leser mit `RM=0` wird nicht
   unterstützt. Die Sicherheitsprüfung nicht abschalten.
4. Unter WSL2 muss das Gerät in Linux tatsächlich sichtbar sein. Wenn das
   Passthrough nicht zuverlässig funktioniert, natives Linux verwenden.

**Ergebnis:** Größe und Gerätekennung passen zur Karte. Im Installer erneut
wählen; nach jedem Einstecken kann sich der Gerätename ändern.

<a id="keine-ip-adresse"></a>

## 🌐 Keine IP-Adresse

**Ort: Box, Router und PC; noch keine Änderungen am Bootsystem.**

1. Exakte Platinenrevision, SD-Einsetzen bei ausgeschalteter Box und
   erfolgreiches Ende des Schreibwerkzeugs kontrollieren.
2. Ethernet-Kabel, Router-Port und passende Stromversorgung prüfen. Der
   dokumentierte Weg verwendet kein WLAN.
3. Im Router nach einer neuen DHCP-Lease suchen. PC und Box dürfen nicht
   durch ein Gastnetz oder Client-Isolation voneinander getrennt sein.
4. Ein schwarzer HDMI-Bildschirm allein beweist keinen Bootfehler.

Öffne unter [Windows den Router mit PowerShell](INSTALLATION.md#windows-router-oeffnen)
oder starte unter [Ubuntu die automatische T95-Suche](INSTALLATION.md#ubuntu-t95-direkt-suchen).
Ein fehlender Suchtreffer allein beweist keinen Bootfehler. Ein Gastnetz oder
die Auswahl einer anderen Verbindung kann die Box verbergen.

**Ergebnis:** Mit einer gefundenen Adresse zur
[SSH-Anmeldung](INSTALLATION.md#4-erstes-ssh-login-und-normalen-benutzer-einrichten)
zurückkehren. Bleibt die Box ohne Adresse, den
[Bootfehler mit UART eingrenzen](BOOT_TROUBLESHOOTING.md). Adapter und
Verdrahtung müssen zuerst nach [UART-Anleitung](UART_BRINGUP.md) geprüft sein.
Die eMMC wird zur Reparatur nicht gelöscht.

<a id="ssh-anmeldung-scheitert"></a>

## 🔑 SSH-Anmeldung scheitert

**Auf dem Linux-PC, normaler Benutzer; `sudo` wo angegeben:**

```bash
read -r -p 'IP-Adresse der T95: ' T95_IP
```

Gib die **IPv4-Adresse der T95** aus der [Geräteliste des Routers](INSTALLATION.md#t95-in-der-router-geraeteliste) ein.
Die Router-IP öffnet nur die Verwaltung des Routers. Drücke Enter.

**Im selben PC-Terminal für die erste Anmeldung**

```bash
ssh -v "root@$T95_IP"
```

Dieser Diagnoseaufruf gilt für das **erste** Login. Nach der Ersteinrichtung
verwende deinen normalen Benutzernamen anstelle von `root`.

| Meldung | Nächster Schritt |
| --- | --- |
| `Connection timed out` / `No route to host` | Adresse, Ethernet, gemeinsames LAN und vollständigen Start prüfen |
| `Connection refused` | Adresse der richtigen Box zuordnen; beim Erststart werden SSH-Schlüssel erzeugt. Bei dauerhaftem Fehler SSH-Dienst über UART prüfen |
| `Permission denied` | Erstlogin: Root-Passwort der persönlichen Kopie; später: normales Linux-Passwort. Unveränderte öffentliche Images haben keinen Passwortzugang |
| `REMOTE HOST IDENTIFICATION HAS CHANGED` | Erst klären, ob die Box neu installiert wurde oder eine andere Maschine diese IP erhalten hat; Fingerprint über vertrauenswürdige UART-Konsole vergleichen |

Nur wenn eine bekannte Neuinstallation und der neue Schlüssel bestätigt sind,
kann auf dem **PC** der alte Eintrag entfernt werden:

**Auf dem Linux-PC, normaler Benutzer; `sudo` wo angegeben:**

```bash
ssh-keygen -R "$T95_IP"
```

Danach erneut verbinden und den bestätigten Schlüssel prüfen. Eine pauschale
Deaktivierung der SSH-Schlüsselprüfung ist kein Reparaturschritt.

**Ergebnis:** Login als vorgesehener Benutzer und `sudo -v` funktionieren.
Passwörter, private Schlüssel und unbereinigte Diagnoseausgaben nicht veröffentlichen.

<a id="kernelstand-weicht-ab"></a>

## 🔒 Kernelstand weicht ab

**Auf der T95, normaler SSH-Benutzer; `sudo` wo angegeben:**

```bash
uname -r
apt-mark showhold
dpkg-query -W linux-image-current-sunxi64 linux-dtb-current-sunxi64
```

Erwartet: `6.18.48-current-sunxi64` und beide Pakete in der Hold-Liste.
Fehlen nur die Sperren beim richtigen Kernel, mit
[Schritt 5](INSTALLATION.md#5-kernel-und-dtb-vor-updates-schützen) fortfahren.
Bei einer anderen Kernelversion keine weitere Aktualisierung und keine
zufälligen DTB-Wechsel durchführen. Ein bekannt funktionierendes
[SD-Backup wiederherstellen](BACKUP.md#wiederherstellung-auf-dieselbe-oder-eine-ersatzkarte)
oder eine separate SD aus dem geprüften Release vorbereiten. Vorher benötigte
Dateien sichern.

<a id="freigabe-fehlt-oder-zugriff-wird-abgelehnt"></a>

## 📂 Freigabe fehlt oder Zugriff wird abgelehnt

**Auf der T95, normaler SSH-Benutzer; `sudo` wo angegeben:**

```bash
sudo testparm -s
systemctl --no-pager --full status smbd
findmnt -T /srv/t95-sd-data/Share
```

**Ergebnis:** `[T95-DATA]` verweist auf deinen gewählten Ordner und `smbd`
ist aktiv. Beim empfohlenen Erststart zeigt `findmnt` das System-Dateisystem
der SD. Bei bewusst gewählter eMMC stattdessen deren tatsächlichen Pfad und
Mount prüfen. Der Freigabename allein sagt nichts über den Datenträger aus.

Öffne auf dem **Client-PC im Dateimanager** die Serveradresse
`smb://<T95-IP>/T95-DATA`, unter Windows `\\<T95-IP>\T95-DATA`.
Ersetze `<T95-IP>` durch die **IPv4-Adresse der T95** aus der [Geräteliste des Routers](INSTALLATION.md#t95-in-der-router-geraeteliste). Verwende den normalen
Linux-Benutzernamen und dessen **Samba-Passwort**. Ein falsches gespeichertes
Clientpasswort gegebenenfalls im Dateimanager ersetzen.

Wenn das Samba-Passwort neu gesetzt werden muss, auf der **T95** als
betroffener normaler Benutzer ausführen:

**Auf der T95, normaler SSH-Benutzer; `sudo` wo angegeben:**

```bash
sudo smbpasswd -a "$(id -un)"
```

`net usershare list` zeigt **nur dynamische Benutzerfreigaben**, keine feste
`T95-DATA`-Freigabe. Ohne eingehängtes USB-Laufwerk ist eine leere Ausgabe
normal. Für USB-Probleme den nächsten Abschnitt verwenden.

**Ergebnis:** Eine kleine Testdatei lässt sich vom Client schreiben und lesen.
Für weitere Prüfungen siehe [Samba-Modul](../server/samba-usb/README.md#nach-der-installation-prüfen).
Eine Neuinstallation des Moduls ersetzt dessen Samba-Konfiguration und ist
kein erster Diagnoseschritt. Der [Update-Modus](../server/samba-usb/README.md#vorhandene-einrichtung-aktualisieren) erhält die vorhandene Samba-Konfiguration.

<a id="usb-laufwerk-fehlt-oder-ist-belegt"></a>

## 🔌 USB-Laufwerk fehlt oder ist belegt

**Auf der T95, normaler SSH-Benutzer; `sudo` wo angegeben:**

```bash
sudo usb-eject --status
lsblk -o NAME,SIZE,FSTYPE,LABEL,MOUNTPOINTS
sudo -u "$(id -un)" net usershare list
sudo journalctl -t T95-USB-SHARE --no-pager -n 30
systemctl --user --no-pager --full status udiskie.service
```

Ein eingebundenes Laufwerk sollte unter `/media/<Benutzer>/...` stehen und
eine eigene Freigabe besitzen. Ohne Label heißen diese beispielsweise
`Extern-USB-1`; mit Label wird der Name daraus abgeleitet. Bei fehlendem
Gerät Kabel und Stromversorgung prüfen. USB-Festplatten können externe
Versorgung benötigen. Vorhandene Daten nicht zur Fehlerbehebung formatieren.

Zum Auswerfen den tatsächlichen Freigabenamen aus der Liste auswählen:

**Auf der T95, normaler SSH-Benutzer; `sudo` wo angegeben:**

```bash
read -r -p 'USB-Freigabename aus der Liste: ' T95_SHARE
```

Den Namen des gewünschten Laufwerks eingeben und Enter drücken. Dann nur dieses Laufwerk auswerfen:

**Auf der T95, normaler SSH-Benutzer; `sudo` wo angegeben:**

```bash
sudo usb-eject "$T95_SHARE"
```

Bei `DeviceBusy` auf Clients geöffnete Dateien und VLC-Wiedergaben schließen,
auch ein Terminal darf nicht im USB-Verzeichnis stehen. Dann den Auswurf
wiederholen. Kein erzwungenes Aushängen und kein Abziehen während Schreibzugriffen.

**Ergebnis:** Erst nach erfolgreichem Auswurf abziehen. Wiedereinstecken
erzeugt die Freigabe erneut. Andere Laufwerke werden während des Auswurfs weiter eingebunden; ein fehlgeschlagener Teilvorgang kann erneut aufgerufen werden. Weitere Diagnose:
[Samba-/USB-Fehlerhilfe](../server/samba-usb/docs/TROUBLESHOOTING.md).

<a id="dashboard-oder-bluetooth-funktioniert-nicht"></a>

## 🧩 Dashboard oder Bluetooth funktioniert nicht

**Auf der T95, normaler SSH-Benutzer; `sudo` wo angegeben:**

```bash
t95-dashboard status
t95-bluetooth status
```

Bei `command not found` zuerst prüfen, ob du auf der T95 angemeldet bist und das jeweilige Modul installiert hast.
Für lokale Aufrufe von `server/setup/t95_setup.py` verwende auf der T95 einen [separaten Checkout von `main`](../server/setup/README.md#lokaler-checkout). Die Werkzeuge auf dem PC sind an den Release-Tag gebunden und können von `main` abweichen.

Ein vollständiges [SD-Backup](BACKUP.md) ist ein optionaler Rückweg. Einzelheiten, Rücknahme
und Audio-Diagnose stehen in [Dashboard](SSH_DASHBOARD.md),
[Bluetooth](../server/bluetooth/README.md) und [Musikplayer](MUSIKPLAYER_CHEATSHEET.md).
