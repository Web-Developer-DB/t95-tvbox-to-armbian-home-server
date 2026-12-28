<a id="home-server-installieren"></a>

# 🚀 Home-Server installieren

**Deutsch** | [English](INSTALLATION.en.md)

Diese Anleitung führt von der passenden TV-Box bis zum ersten Dateizugriff.
Terminalbedienung und die Verbindung zur Box werden erklärt. Verwende den
empfohlenen Skriptweg; die [manuelle Alternative](#manuelle-alternative-zur-sd-vorbereitung)
ersetzt ausschließlich die SD-Vorbereitung in Schritt 2.

| Phase | Wo? | Ziel |
| --- | --- | --- |
| 🔎 [1. Vorbereiten](#1-hardware-und-pc-vorbereiten) | Box + Linux-PC | Platine, Werkzeug und Platz prüfen |
| 💾 [2. SD erstellen](#2-persönliche-sd-karte-erstellen) | Linux-PC | Eigenes Passwort und geprüfte SD |
| 🌐 [3–4. Verbinden](#3-box-starten-und-netzwerkadresse-finden) | Box, Router + PC | IP finden und Benutzer einrichten |
| 🔒 [5. Kernel schützen](#5-kernel-und-dtb-vor-updates-schützen) | T95 per SSH | Kernel und DTB vor Updates sperren |
| 🗂️ [6. Optional sichern](#6-grundsystem-sichern) | T95 → Linux-PC | Eingerichteten SD-Stand aufbewahren |
| 📂 [7–8. Nutzen](#7-dateiserver-einrichten) | T95 + Client-PC | Dateizugriff und optionale Erweiterungen |

[Startseite](../README.md) · [Hilfe nach Symptomen](TROUBLESHOOTING.md)

> [!TIP]
> **Zum ersten Mal im Terminal?** Lies zuerst „So benutzt du die Befehle“. Danach die nummerierten Schritte der Reihe nach ausführen. Die manuelle SD-Vorbereitung ist eine Alternative, kein Zusatzschritt.

<a id="so-benutzt-du-die-befehle"></a>

## ⌨️ So benutzt du die Befehle

Öffne auf dem Linux-PC im Anwendungsmenü **Terminal**. Einen Befehl kopierst
du in das Fenster und führst ihn mit **Enter** aus. Auswendiglernen ist nicht nötig.

- **Auf dem Linux-PC** bedeutet: auf deinem Computer, etwa für die SD-Vorbereitung.
- **Auf der T95** bedeutet: in der SSH-Verbindung aus Schritt 4. SSH ist der
  Fernzugriff auf die Box; Befehle laufen dort, obwohl das Fenster auf dem PC steht.
- **Normaler Benutzer** ist dein persönliches Konto statt `root`.
  `sudo` erlaubt eine Verwaltungsaktion und fragt eventuell nach dessen Passwort.
- Beim Passworttippen erscheinen keine Zeichen oder Sternchen. Passwort eingeben und Enter drücken.
- Die Blöcke der Reihe nach ausführen. Fragt ein Befehl etwas, erst antworten,
  dann den nächsten Block kopieren. **Ergebnis** beschreibt eine Antwort der Box;
  diesen Text nicht eingeben.
- Bei Fehlern vor dem Weiterarbeiten die verlinkte Hilfe lesen. Zusammengehörige
  Schritte im selben Fenster ausführen, damit Adressen und Pfade erhalten bleiben.

<a id="1-hardware-und-pc-vorbereiten"></a>

## 🔎 1. Hardware und PC vorbereiten

**Ort: ausgeschaltete Box und Linux-PC, noch keine Schreibbefehle.**

- Prüfe den Platinenaufdruck **`H616-T95MAX-AXP313A-V3.0`** anhand der
  [Hardware-Fotos](../README.md#hardware-fotos). Der Gehäusename „T95“ genügt
  nicht. Bei anderer oder unbekannter Platine hier stoppen und den
  [Entwicklerpfad](PORTING.md) verwenden.
- Halte eine entbehrliche microSD, einen **USB-Kartenleser**, ein Netzwerkkabel
  zum Router und die passende, zuverlässige Stromversorgung der Box bereit.
  Der Schreiber unterstützt wechselbare USB-Geräte mit `RM=1` und `/dev/sdX`.
  Interne Kartenleser mit `/dev/mmcblk*` werden nicht unterstützt.
- Die Karte muss größer als das Rohimage sein: **1.535.115.264 Byte**. Die
  Referenzbox verwendete 128 GB; das ist keine Mindestanforderung. Für Daten
  und Pakete wird zusätzlich freier Platz benötigt. Auf dem PC sollten für
  Download, Rohimage, persönliche Kopie und temporäres Dateisystem zusammen
  **mindestens 6 GB** frei sein; auch `/tmp` braucht etwa 1,6 GB freien Platz.
- **Nur für ein optionales SD-Backup:** Auf einem anderen Datenträger mindestens
  die gesamte SD-Kartengröße freihalten. Bei einer 128-GB-Karte kann das Backup
  fast so viel Platz benötigen. Die 6 GB oben gelten für die Image-Vorbereitung;
  ohne SD-Backup brauchst du diesen zusätzlichen Backup-Platz nicht.
- Die Box wird per **Ethernet und SSH** bedient. WLAN und eine HDMI-Anzeige
  gehören nicht zu den bestätigten Voraussetzungen dieses Serverwegs.

**Auf dem Linux-PC, normaler Benutzer; `sudo` wo angegeben:**

```bash
sudo apt update
sudo apt install -y bash git curl xz-utils coreutils util-linux e2fsprogs openssl parted udev sudo gawk openssh-client
df -h "$HOME" /tmp
```

`e2fsprogs` liefert `debugfs` und `e2fsck`, `parted` liefert `partprobe`.
Prüfe, dass die Werkzeuge vorhanden sind:

**Auf dem Linux-PC, normaler Benutzer; `sudo` wo angegeben:**

```bash
for tool in bash git curl xz sha256sum lsblk dd debugfs e2fsck openssl partprobe udevadm sudo awk ssh scp; do
  command -v "$tool" || { printf "Fehlt: %s\n" "$tool"; break; }
done
```

**Ergebnis:** Alle Werkzeugnamen haben einen Pfad; Home- und Temp-Dateisystem
haben ausreichend Platz. Bei fehlenden Werkzeugen [hier weiter](TROUBLESHOOTING.md#werkzeug-fehlt).

Für die automatische IP-Suche auf nativem Ubuntu kannst du die Werkzeuge gleich mitinstallieren:

```bash
sudo apt install -y iproute2 nmap
```

### Windows und WSL2

Der empfohlene Weg verwendet natives Linux. Unter Windows benötigen die
PC-Schritte eine Ubuntu-/Debian-Shell in WSL2 und einen zuverlässig
durchgereichten USB-Kartenleser, der in `lsblk` als `/dev/sdX`, `TRAN=usb`,
`RM=1` und `TYPE=disk` erscheint. Ein Windows-Laufwerksbuchstabe genügt nicht.
Die Bash-Blöcke gehören nicht in PowerShell. Wenn diese Gerätezuordnung nicht
funktioniert, führe die SD-Schritte auf einem nativen Linux-System aus.
Nach dem SD-Schreiben kann der SSH-Client auch unter Windows verwendet werden.
UART/FEL benötigen jeweils gesonderten USB-/Seriellzugriff; siehe
[UART-Anleitung](UART_BRINGUP.md). macOS ist für die PC-Skripte nicht dokumentiert.

<a id="2-persönliche-sd-karte-erstellen"></a>

## 💾 2. Persönliche SD-Karte erstellen

> [!CAUTION]
> Das ausgewählte USB-Medium wird vollständig überschrieben. Ziehe andere
> USB-Datenträger nach Möglichkeit ab. Prüfe Größe, Modell und Seriennummer
> des Kartenlesers, bevor du den angezeigten Gerätenamen bestätigst.

Wähle genau einen der beiden Wege passend zu deiner Box.

<a id="4gb-preview"></a>

### 4 GB RAM · Preview 1

Der Hardwaretest für `H616-T95MAX-AXP313A-V3.0` steht noch aus. Bewahre
deine funktionierende Karte auf und verwende eine separate microSD.
Nach Veröffentlichung von `v1.0.2-4gib-preview.1` genügt auf dem Linux-PC
als normaler Benutzer dieser Befehl.

```bash
t95_preview=$(curl -fsSL 'https://raw.githubusercontent.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/v1.0.2-4gib-preview.1/tools/install-t95-4gib-preview.sh') && bash -c "$t95_preview"
```

Der Installer prüft Download und Rohimage. Gib das Root-Passwort zweimal
ein. Antworte mit **J** zum Schreiben und bestätige den **genauen Gerätepfad**
der Testkarte. Enter ohne Gerätepfad bricht ab. Die persönliche Kopie unter
`~/t95-4gb-preview/` bleibt privat. Bei einem zweiten Start kannst du sie wiederverwenden.

Nach erfolgreicher Schreibprüfung direkt mit [Schritt 3](#3-box-starten-und-netzwerkadresse-finden)
weitermachen. Bitte nach dem Kaltstart per SSH auf der Box diese beiden
Ausgaben im Issue teilen. Dafür genügt ein normaler Benutzer.

```sh
grep '^MemTotal:' /proc/meminfo
for reg in /sys/firmware/devicetree/base/memory*/reg; do
  [ -r "$reg" ] || continue
  od -An -v -tx1 "$reg"
done
```

Falls die Box mit der Preview nicht startet, trenne sie vom Strom und
setze die funktionierende Karte wieder ein. Melde im Issue, ob die Box
über Ethernet erreichbar war.

### 2 GB RAM · Stabile Version v1.0.1

**Auf dem Linux-PC, normaler Benutzer; `sudo` wo angegeben:**

```bash
mkdir -p "$HOME/t95-install"
cd "$HOME/t95-install"
export T95_WORKDIR="$PWD"
bash <(curl -fsSL https://raw.githubusercontent.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/main/tools/install-t95-release.sh)
```

Das Startskript kommt von `main`, lädt das Basisimage **`v1.0.1`** und bezieht
seine Image-Werkzeuge ausdrücklich vom **Tag `v1.0.1`**. Optionale Servermodule
werden separat von `main` bezogen; siehe [Quellstände](../README.md#quellstände).

Der Installer lädt und prüft das Image, fragt zweimal verdeckt nach deinem
eigenen **ersten Root-Passwort** und erzeugt die persönliche Kopie. Bei der
SD-Frage bestätigst du mit `J` und anschließend mit dem exakten Gerätenamen.
Ohne Zustimmung wird nur die persönliche Image-Datei vorbereitet.

**Ergebnis:** Nach dem Schreiben erscheint
`ERFOLG: SD-Karte ist vorbereitet.`. Der Schreiber hat die Daten zurückgelesen
und geprüft. Erst dann die Karte sicher entfernen. Bei Abbruch
[die passende Fehlermeldung nachschlagen](TROUBLESHOOTING.md).

Bei einem erneuten Start kannst du eine passende persönliche Kopie
wiederverwenden oder eine neue mit Zeitstempel erzeugen. Ein neuer Ordner ist
nicht erforderlich. Das Passwort der wiederverwendeten Kopie bleibt dasselbe.

> [!IMPORTANT]
> Das öffentliche Image hat **kein Standardpasswort** und ist vor der
> Personalisierung nicht per Passwort loginfähig. Schreibe die `.img.xz`
> nicht unverändert mit einem anderen Flashprogramm auf SD. Persönliche
> `.img`- und `.t95-provisioned-manifest`-Dateien bleiben privat.

<a id="3-box-starten-und-netzwerkadresse-finden"></a>

## 🌐 3. Box starten und Netzwerkadresse finden

Setze die vorbereitete SD in die ausgeschaltete T95 ein. Verbinde ihren
LAN-Anschluss mit dem Router. Der PC muss im selben Heimnetz sein.
Wähle den passenden Weg:

- [Ubuntu: T95 direkt suchen](#ubuntu-t95-direkt-suchen)
- [Windows: Router öffnen und T95-IP finden](#windows-router-oeffnen)
- [Router-Oberfläche schon geöffnet? Zur Geräteliste](#t95-in-der-router-geraeteliste)

<a id="alternative-unter-ubuntu-die-t95-im-heimnetz-finden"></a>
<a id="ubuntu-t95-direkt-suchen"></a>

### Ubuntu: T95 direkt suchen

Öffne auf dem **Ubuntu-PC** mit **Strg + Alt + T** ein Terminal. Kopiere den
Befehl und drücke Enter. Er lädt das Skript von GitHub und startet die Suche,
sobald der Download erfolgreich war:

```bash
t95_finder=$(curl -fsSL 'https://raw.githubusercontent.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/main/tools/find-t95.sh') && bash -c "$t95_finder"
```

Das Skript zeigt das ermittelte Heimnetz an und führt dich durch das
Einschalten der T95 oder das kurzzeitige Abziehen ihres LAN-Kabels. Für die
Gerätesuche kann `sudo` nach dem Passwort deines Ubuntu-Benutzers fragen.
Bei eindeutiger Zuordnung zeigt das Skript eine wahrscheinliche T95-IP und den
fertigen SSH-Befehl. Weiter mit [Schritt 4](#4-erstes-ssh-login-und-normalen-benutzer-einrichten).
Falls die Suche keine eindeutige Adresse liefert, öffne die
[Router-Geräteliste](#t95-in-der-router-geraeteliste).

**Skript manuell starten:** Öffne [`find-t95.sh` auf GitHub](../tools/find-t95.sh).
Kopiere den Quelltext in eine lokale Datei namens `find-t95.sh` oder lade
die Datei über **Raw** herunter. Öffne im Speicherordner ein Terminal:

```bash
bash ./find-t95.sh
```

<a id="windows-router-oeffnen"></a>

### Windows: Router öffnen und T95-IP finden

Schalte die T95 ein. Öffne über das Windows-Startmenü **PowerShell**.
Kopiere den gesamten Block und drücke Enter. Er zeigt die Router-IP an und
öffnet die Oberfläche im Browser. Falls mehrere Router angezeigt werden,
wähle die Nummer der Verbindung zu deinem Heimnetz.

```powershell
& {
    $routers = @(Get-NetIPConfiguration | ForEach-Object {
        $connection = $_
        foreach ($gateway in $connection.IPv4DefaultGateway) {
            if ($gateway.NextHop -and $gateway.NextHop -ne '0.0.0.0') {
                [pscustomobject]@{ Connection = $connection.InterfaceAlias; Address = $gateway.NextHop }
            }
        }
    } | Sort-Object Address -Unique)

    if ($routers.Count -eq 0) {
        Write-Host 'Kein Router gefunden. Verbinde den PC mit deinem Heimnetz und versuche es erneut.'
        return
    }

    $choice = 1
    if ($routers.Count -gt 1) {
        for ($i = 0; $i -lt $routers.Count; $i++) {
            Write-Host ("{0}) {1} ({2})" -f ($i + 1), $routers[$i].Connection, $routers[$i].Address)
        }
        if (-not [int]::TryParse((Read-Host 'Nummer der Verbindung zu deinem Heimrouter'), [ref]$choice) -or
            $choice -lt 1 -or $choice -gt $routers.Count) {
            Write-Host 'Ungültige Auswahl. Starte den Befehl erneut.'
            return
        }
    }

    $address = $routers[$choice - 1].Address
    Write-Host "Router-IP: ${address}"
    Start-Process "http://$address"
}
```

Melde dich bei deinem Router an und folge der Anleitung zur Geräteliste.

<a id="t95-in-der-router-geraeteliste"></a>

### T95 in der Router-Geräteliste finden

1. Schalte die T95 ein, falls sie noch aus ist.
2. Öffne im Router **Verbundene Geräte** oder **Heimnetz → Netzwerk**. Bei
   einer FRITZ!Box findest du die Liste unter **Netzwerkverbindungen**.
3. Notiere die **IPv4-Adresse der T95**. Wenn der Gerätename unklar ist,
   vergleiche die Liste vor und nach dem Abziehen und Wiedereinstecken
   **nur des LAN-Kabels an der T95**. Achte darauf, welches Gerät wieder als
   verbunden erscheint. Lass die Stromversorgung angeschlossen.

Weiter mit [Schritt 4](#4-erstes-ssh-login-und-normalen-benutzer-einrichten).
Falls die Box keine Adresse erhält, siehe [Netzwerk und Start prüfen](TROUBLESHOOTING.md#keine-ip-adresse).

<a id="4-erstes-ssh-login-und-normalen-benutzer-einrichten"></a>

## 🔑 4. Erstes SSH-Login und normalen Benutzer einrichten

Wenn der Ubuntu-Finder den fertigen SSH-Befehl angezeigt hat, kannst du ihn
direkt ausführen. Sonst kopiere den Block für dein System und gib die
IPv4-Adresse der T95 aus Schritt 3 ein.

**Ubuntu oder andere Linux-Shell:**

```bash
read -r -p 'IP-Adresse der T95: ' T95_IP
ssh "root@$T95_IP"
```

**Windows PowerShell:**

```powershell
$T95_IP = Read-Host 'IP-Adresse der T95'
ssh "root@$T95_IP"
```

Beim ersten Kontakt zeigt SSH einen neuen Hostschlüssel-Fingerprint. Das ist
der Schlüssel der Box, nicht dein Passwort. Prüfe die Gerätezuordnung wie in
Schritt 3 beschrieben; ein unabhängiger Fingerprint-Abgleich ist über eine vertrauenswürdige
lokale UART-Konsole mit `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`
möglich. Bestätige den Schlüssel erst nach der Zuordnung. Bei einer
Schlüsselwarnung nach einem früheren Login [hier weiter](TROUBLESHOOTING.md#ssh-anmeldung-scheitert).

Melde dich mit dem in Schritt 2 gewählten Root-Passwort an. Während einer
Passworteingabe erscheinen keine Zeichen. Schließe Armbians Erststartdialog
einschließlich Passwortänderung und Anlage eines normalen Benutzers ab.
Notiere dessen Namen für deine eigene Verwendung.

**Ergebnis:** Ein normaler Benutzer mit `sudo` existiert. Beende bei Bedarf
die Root-Sitzung mit `exit`. Falls der Dialog die Sitzung bereits beendet hat,
verbinde dich direkt erneut. Die nächsten Befehle laufen wieder auf dem PC:

**Ubuntu oder andere Linux-Shell:**

```bash
read -r -p 'IP-Adresse der T95: ' T95_IP
read -r -p 'Normaler Linux-Benutzer auf der T95: ' T95_LOGIN
ssh "$T95_LOGIN@$T95_IP"
```

**Windows PowerShell:**

```powershell
$T95_IP = Read-Host 'IP-Adresse der T95'
$T95_LOGIN = Read-Host 'Normaler Linux-Benutzer auf der T95'
ssh "$T95_LOGIN@$T95_IP"
```

**Auf der T95, normaler SSH-Benutzer; `sudo` wo angegeben:**

```bash
whoami
sudo -v
```

`whoami` muss deinen normalen Benutzer zeigen, nicht `root`. `sudo` fragt
nach dessen Linux-Passwort. Bei Problemen [Zugang prüfen](TROUBLESHOOTING.md#ssh-anmeldung-scheitert).

| Zugang | Welches Passwort? |
| --- | --- |
| Erstes `root`-Login | Passwort aus der Image-Personalisierung; danach gilt eine Änderung im Erststartdialog |
| SSH als normaler Benutzer | Linux-Passwort dieses Benutzers |
| `sudo` als normaler Benutzer | dasselbe Linux-Passwort |
| Dateifreigaben über Samba | eigenes Samba-Passwort, später im Samba-Setup gesetzt |

<a id="5-kernel-und-dtb-vor-updates-schützen"></a>

## 🔒 5. Kernel und DTB vor Updates schützen

> [!CAUTION]
> Führe vor diesem Schritt kein `apt upgrade`, `apt full-upgrade` oder
> `armbian-upgrade` aus. Der Kernel und die DTB-Hardwarebeschreibung müssen
> zur geprüften Platine passen. Ein Ersatz kann Boot oder Ethernet beeinträchtigen.

**Auf der T95, normaler SSH-Benutzer; `sudo` wo angegeben:**

```bash
sudo apt-mark hold linux-image-current-sunxi64 linux-dtb-current-sunxi64
apt-mark showhold
uname -r
```

**Ergebnis:** Die Liste enthält beide Paketnamen; die Kernelversion ist
`6.18.48-current-sunxi64`. Bei Abweichung [stoppen und prüfen](TROUBLESHOOTING.md#kernelstand-weicht-ab).
Normale Debian-/Armbian-Pakete dürfen danach aktualisiert werden.
Ein bewusstes Kernel-/DTB-Update benötigt ein Backup und erneute
Hardwareprüfung; siehe [Release-Handbuch](RELEASE.md#den-geprüften-kernel-dtb-stand-schützen).

<a id="6-grundsystem-sichern"></a>

<a id="6-grundsystem-sichern-optional"></a>

## 🗂️ 6. Grundsystem sichern (optional)

**Dieser Schritt ist freiwillig.** Du kannst das Grundsystem über diese
Installationsanleitung jederzeit neu auf SD installieren und Konten sowie
Dienste erneut einrichten. Ein vollständiges SD-Backup bewahrt stattdessen
den eingerichteten Zustand mit Benutzerkonten, Einstellungen und Dateien
auf der SD zum Sicherungszeitpunkt. Persönliche Dateien kannst du auch
einzeln sichern.

**Ohne Backup weiter:** Lass die Box eingeschaltet und gehe direkt zu
[Schritt 7](#7-dateiserver-einrichten). Den folgenden Abschaltbefehl dann überspringen.

<details>
<summary>Optional: Backup des Grundsystems jetzt erstellen</summary>

**Auf der T95, normaler SSH-Benutzer; `sudo` wo angegeben:**

```bash
sudo poweroff
```

Nach vollständigem Herunterfahren die Karte entnehmen und auf dem Linux-PC
ein [vollständiges SD-Backup](BACKUP.md) erstellen und prüfen. Dieses Backup
sichert das funktionierende Grundsystem vor der Installation von Diensten.
Es enthält persönliche Zugangsdaten und bleibt privat.

**Ergebnis:** Backup und Prüfsumme liegen auf einem anderen Datenträger.
Die SD wieder in die ausgeschaltete Box einsetzen, Ethernet verbinden,
starten und wie in Schritt 4 als normaler Benutzer per SSH anmelden.

</details>

<a id="7-dateiserver-einrichten"></a>

## 📂 7. Dateiserver einrichten

**T95 · normaler SSH-Benutzer mit `sudo`:** Folge jetzt der Anleitung
[Dateiserver einrichten](../server/samba-usb/README.md#schnellstart-reproduzierbare-wiederherstellung).
Sie ist die maßgebliche Anleitung für Installation und Clienttest; die Befehle
werden hier nicht erneut aufgeführt.

Der empfohlene Aufruf setzt `DATA_PATH=/srv/t95-sd-data/Share` ausdrücklich:
Die feste Freigabe **`T95-DATA` liegt auf der System-SD**. USB-Sticks und
USB-Festplatten erscheinen zusätzlich als eigene Freigaben. Das Skript
partitioniert oder formatiert die interne eMMC nicht.

**Ergebnis:** Das Skript meldet `Fertig.`. Öffne auf deinem PC
`smb://<T95-IP>/T95-DATA` im Dateimanager, melde dich mit deinem normalen
Benutzernamen und dem Samba-Passwort an und schreibe und lies eine Testdatei.
Die Adresse ist ein Dateimanagerpfad, kein Terminalbefehl.
Bei Problemen [Freigaben und Anmeldung prüfen](TROUBLESHOOTING.md#freigabe-fehlt-oder-zugriff-wird-abgelehnt).

<a id="8-alltag-und-optionale-erweiterungen"></a>

## 🧭 8. Alltag und optionale Erweiterungen

Die [Alltagsanleitung](DAILY_USE.md) erklärt erneutes Anmelden, Neustart und Herunterfahren.

- [USB sicher auswerfen](../server/samba-usb/README.md#usb-sicher-auswerfen),
  bevor du ein Laufwerk abziehst; danach Wiedereinstecken und Zugriff testen.
- Optional ein [SD-Backup](BACKUP.md) des fertig eingerichteten Systems anlegen.
  Es erfasst keine Daten auf USB oder eMMC: Eigene Daten dort separat regelmäßig sichern.
- [Dashboard](SSH_DASHBOARD.md) und [Bluetooth-Musikplayer](../server/bluetooth/README.md)
  erst nach dem Grundsystem einrichten. Die dokumentierten Schritte wurden vom
  Projektbetreiber am 17.10.2026 geprüft und als funktionsfähig bestätigt.
- [eMMC als Datenlaufwerk](TECHNICAL_REFERENCE.md#emmc-als-internes-datenlaufwerk)
  ist eine spätere Erweiterung mit eigener Sicherung, Partitionierung und Einbindung.

Ein vollständiger Durchlauf genau dieser neu geordneten Anleitung auf einer
separaten SD ist noch offen. Die [Abnahme-Checkliste](VALIDATION.md#abnahme-der-installationsanleitung)
benennt die erforderlichen Nachweise.

<a id="manuelle-alternative-zur-sd-vorbereitung"></a>

## 🛠️ Manuelle Alternative zur SD-Vorbereitung

**Linux-PC · normaler Benutzer mit `sudo` für den Schreibschritt.**
Diese Alternative ersetzt **nur Schritt 2**. Verwende sie bei einer neuen
Vorbereitung; nach erfolgreichem Skriptlauf ist sie nicht zusätzlich nötig.
Voraussetzungen und Hardwareprüfung aus Schritt 1 gelten weiterhin.

### A. Release herunterladen und prüfen

**Auf dem Linux-PC, normaler Benutzer; `sudo` wo angegeben:**

```bash
mkdir -p "$HOME/t95-install"
cd "$HOME/t95-install"
git clone --branch v1.0.1 --depth 1 \
  https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server.git t95-release-tools
curl -fL --retry 3 -O https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/releases/download/v1.0.1/T95-H616-AXP313A-Armbian-26.8.4-6.18.48-v1.0.1.img.xz
curl -fL --retry 3 -O https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/releases/download/v1.0.1/SHA256SUMS
grep -F '  T95-H616-AXP313A-Armbian-26.8.4-6.18.48-v1.0.1.img.xz' SHA256SUMS | sha256sum -c -
```

**Ergebnis:** Die Image-Prüfung meldet `OK`. Die Prüfsummenliste enthält auch
Entwicklerdateien; dieser Weg prüft gezielt das heruntergeladene Image.
Wenn `t95-release-tools` bereits existiert, nicht überschreiben; verwende den
empfohlenen Installer oder einen neuen Arbeitsordner.

### B. Persönliche Kopie erzeugen

Im selben PC-Terminal:

**Auf dem Linux-PC, normaler Benutzer; `sudo` wo angegeben:**

```bash
cd "$HOME/t95-install"
xz -dk --keep T95-H616-AXP313A-Armbian-26.8.4-6.18.48-v1.0.1.img.xz
mkdir -p t95-private
bash t95-release-tools/tools/provision-t95-release-image.sh \
  T95-H616-AXP313A-Armbian-26.8.4-6.18.48-v1.0.1.img \
  t95-private/t95-personal.img PROVISION-T95-ROOT-PASSWORD
```

**Ergebnis:** Nach zweimaliger Passwortabfrage erscheint
`ERFOLG: persönliche lokale Image-Kopie erzeugt.`. Der Bestätigungstext
`PROVISION-T95-ROOT-PASSWORD` ist ein festes Token und bleibt unverändert.
Bei bestehenden Dateien neue Namen wählen oder im empfohlenen Installer
wiederverwenden; der manuelle Weg überschreibt kein persönliches Image.

### C. Karte wählen und geprüft schreiben

**Auf dem Linux-PC, normaler Benutzer; `sudo` wo angegeben:**

```bash
lsblk -b -o NAME,SIZE,MODEL,SERIAL,TRAN,RM,TYPE,MOUNTPOINTS
```

Die ganze Karte anhand der Kriterien aus Schritt 1 prüfen. Danach diese Abfrage starten:

**Auf dem Linux-PC, normaler Benutzer; `sudo` wo angegeben:**

```bash
read -r -p 'Geprüfte SD-Karte, z. B. /dev/sdb: ' T95_SD
```

Den geprüften Gerätenamen eingeben, Enter drücken und erst dann den Schreiber starten:

**Auf dem Linux-PC, normaler Benutzer; `sudo` wo angegeben:**

```bash
bash "$HOME/t95-install/t95-release-tools/tools/write-t95-provisioned-image-to-sd.sh" \
  "$T95_SD" \
  "$HOME/t95-install/t95-private/t95-personal.img" \
  "$HOME/t95-install/t95-private/t95-personal.img.t95-provisioned-manifest" \
  WRITE-T95-PROVISIONED-TO-SDX
```

**Ergebnis:** `ERFOLG: Personalisierte SD wurde vollständig zurückgelesen und geprüft.`
Der Token `WRITE-T95-PROVISIONED-TO-SDX` bleibt unverändert; nur die abgefragte
Geräteadresse bezeichnet deine Karte. Jetzt mit [Schritt 3](#3-box-starten-und-netzwerkadresse-finden)
fortfahren. Die eMMC wird von diesem PC-Schreibweg nicht angesprochen.
