<a id="hostseitige-buildkette"></a>

# 🛠️ Hostseitige Buildkette

**Deutsch** | [English](README.en.md)

Diese Dateien bilden das Laborprotokoll und die hostseitige Konstruktion des
funktionierenden T95-Images ab. Keines der Skripte unter `build/` soll eine
SD-Karte, FEL-Hardware oder die interne eMMC öffnen; Schreibvorgänge auf eine
SD sind ausschließlich unter `tools/` und verlangen ein Bestätigungstoken.

Der aktuelle, auf Hardware geprüfte Startpfad ist in
[../docs/RELEASE.md](../docs/RELEASE.md) beschrieben. Ältere Buildartefakte
mit `BUILT_NOT_HARDWARE_TESTED` bleiben unverändert als historische,
hashbare Beweise erhalten: Ihr Status beschreibt den Zeitpunkt des jeweiligen
Host-Builds, nicht den späteren Hardwaretest des zusammengesetzten Images.

| Dein Vorhaben | Verbindlicher Einstieg |
| --- | --- |
| 🧭 Neue, abweichende H616-Platine | [Öffentlicher Portierungsstart](#öffentlicher-portierungsstart-für-andere-h616-boxen) und [Bring-up-Pfad](../docs/PORTING.md) |
| 🛠️ T95-Release auf dem Host konstruieren | [Buildreihenfolge](#relevante-buildreihenfolge); private Eingaben und Signaturgrenze beachten |
| 🚀 Nur einen Home-Server einrichten | [Installationsanleitung](../docs/INSTALLATION.md); kein eigener Build nötig |

**Ausführungsort:** Linux-PC, Repository-Hauptverzeichnis; normaler Benutzer, `sudo` nur wo angegeben. Die folgenden Beispiele erzeugen Host-Dateien.

<a id="öffentlicher-portierungsstart-für-andere-h616-boxen"></a>

## 🧭 Öffentlicher Portierungsstart für andere H616-Boxen

Für eine fremde, ähnliche H616-Platine nicht die historischen T95-
Zusammensetzungsrezepte verwenden. Der öffentliche Startpfad ist vollständig
hostseitig, benötigt keinen privaten Schlüssel und öffnet keine Blockgeräte:

```bash
bash build/setup-h616-porting-host.sh --check
bash build/fetch-h616-porting-sources.sh
bash build/build-h616-fel-egon.sh
```

Damit entsteht ein flüchtiger `eGON.BT0`-FEL-Diagnose-Loader. Erst wenn UART,
PMIC und DRAM auf dem fremden Board belegt sind, kommt ein SD-TOC0-Test in
Betracht. Dieser ist optional, verlangt einen eigenen lokalen Schlüssel und
ist wegen möglicher Secure-Boot-Vertrauenskette nicht garantiert:

```bash
bash build/build-h616-toc0-test.sh --key /absoluter/pfad/zum/eigenen-key.pem
```

Details, Quell-Commit-Hashes und Sicherheitsgrenzen stehen in
[PORTING_SOURCES.md](PORTING_SOURCES.md) und [../docs/PORTING.md](../docs/PORTING.md).

<a id="relevante-buildreihenfolge"></a>

## 🛠️ Relevante Buildreihenfolge

<a id="package-v102"></a>

### v1.0.2 für Boxen mit 2 und 4 GB paketieren

Im Projektordner unter Linux mit Bash, GNU coreutils, xz, curl, awk und
e2fsprogs ausführen. Platz für Rohimage und ext4-Partition einplanen.

```bash
bash build/create-t95-release-asset.sh v1.0.2
(cd release-assets/v1.0.2 && sha256sum -c SHA256SUMS)
```

[Das Skript](package-t95-v1.0.2.sh) prüft das öffentliche Preview-Archiv und
die Härtungsmetadaten in `release-assets/v1.0.2-4gib-preview.1/`. Fehlende
Eingaben lädt es nach. U-Boot und DTB stammen direkt aus dem geprüften Image.
Der englische Installer enthält alle drei geprüften Hilfsskripte. Für eine
Wiederholung `T95_ASSETS_DIR` auf einen anderen leeren Ordner setzen und
alle sieben Ausgaben vor Veröffentlichung vergleichen.

### Ursprünglicher Build des Basisimages v1.0.1

```bash
export REPO=/pfad/zum/t95-h616-axp313a-projekt
cd "$REPO"

# 1. Geprüfte Armbian-XZ unter images/ vorbereiten (nur Host-Dateien)
bash build/prepare-t95-tanix-6.18-source.sh

# 2. T95-markierten 6.18-DTB aus der geprüften Tanix-Eingabe ableiten.
#    Der Build hält AXP313A-DCDC3 in SPL und Linux-DTB bei 1,36 V.
bash build/build-t95-tanix-6.18-dtb.sh

# 3. Zusammengesetztes Rohimage aus Loader, DTB und Rootfs erzeugen
bash build/assemble-t95-tanix-6.18-ext4-image.sh

# 4. Das Rohimage in ein öffentliches, zugangsdatenfreies Image transformieren
bash build/harden-t95-release-image.sh t95-tanix-6.18-hardened-YYYYMMDD-HHMMSS

# 5. Den Härtungsnachweis gegen das private Quellartefakt auditieren
export SOURCE_ARTIFACT="$REPO/build/artifacts/t95-tanix-6.18-ext4-image-20260914-101300"
export HARDENED_ARTIFACT="$REPO/build/artifacts/t95-tanix-6.18-hardened-YYYYMMDD-HHMMSS"
bash build/audit-t95-generic-release-image.sh "$HARDENED_ARTIFACT" "$SOURCE_ARTIFACT"

# 6. Erst danach GitHub-Release-Assets erzeugen
T95_RELEASE_ARTIFACT="$HARDENED_ARTIFACT" \
  bash build/create-t95-release-asset.sh v1.0.1
```

Der Härtungsschritt sperrt den Root-Account, entfernt alle Hostschlüssel und
die Root-Account-Backups, erzeugt eine Hostkey-Initialisierung vor
`ssh.service`, ersetzt die Armbian-Nach-SSH-Neuerzeugung und bereinigt freie
Ext4-Blöcke. Der Audit sucht anschließend die Payloads des privaten
Ausgangsartefakts im kompletten Ergebnisimage. Das Resultat ist ein
**generisches**, nicht direkt loginfähiges Download-Image; eine lokale
Personalisierung vor dem SD-Schreiben erfolgt mit
`tools/provision-t95-release-image.sh`.

Die Eingabehashes, exakten Artefakte und die nichtreproduzierbare Signaturgrenze
des TOC0-Loaders sind in `docs/RELEASE.md` festgehalten. Der Loader basiert
auf U-Boot `v2024.04`/`25049ad560826f7dc1c4740883b0016014a59789` und TF-A
`v2.10`/`b6c0948400594e3cc4dbb5a4ef04b815d2675808`.

<a id="ram-v102"></a>

## 4-GiB-Preview für H616-T95MAX-AXP313A-V3.0

[Patch 0004](patches/0004-t95-h616-toc0-ram-probe.patch) · [RAM-Test beider Varianten](../docs/VALIDATION.md#ram-v102) · [Historische Preview-Notizen (EN)](PREVIEW_RELEASE_NOTES.md) · [v1.0.2 paketieren](#package-v102)

Der Preview-Build verwendet das generische v1.0.1-Image. Dessen TOC0-Header
enthält keine eGON-Angabe zur RAM-Größe. In diesem Fall prüft U-Boot
v2024.04 höchstens 2 GiB. Patch 0004 erhöht die Prüfgrenze für H616 mit
TOC0 und AArch64 auf 4 GiB. U-Boot übergibt die erkannte Größe an Linux.
Der signierte SPL, TF-A, die Device Trees und die Linux-Partition bleiben
bytegleich. Für diesen Build ist kein privater Schlüssel erforderlich.

```bash
bash build/build-t95-4gib-preview.sh
```

Das Skript prüft zuerst, ob es mit den v1.0.1-Komponenten den ursprünglichen
Loader bytegenau reproduzieren kann. Eine abweichende Toolchain kann zum
Abbruch führen. Der Referenzbuild verwendet Ubuntu 26.04, AArch64 GCC
15.2.0 und Binutils 2.46. Danach prüft das Skript den neuen Loader und
das Dateisystem und vergleicht das wieder entpackte Image mit dem Rohimage.
Die Ausgaben liegen unter `release-assets/v1.0.2-4gib-preview.1/`.

Das Preview-Skript bleibt zur Wiederholung älterer Tests erhalten.
Für v1.0.2 gilt die [aktuelle Anleitung](../docs/INSTALLATION.md).

```bash
bash tools/install-t95-4gib-preview.sh --local release-assets/v1.0.2-4gib-preview.1
```

Nach Änderungen die SHA-256 des Hilfsskripts in `tools/install-t95-release.sh`
und anschließend dessen SHA-256 in `tools/install-t95-4gib-preview.sh` aktualisieren.
Den Installer erneut paketieren und seinen Prüfwert in beiden Sprachfassungen
der Installation, Release-Beschreibung und Testmatrix aktualisieren.
Mit `python3 -m unittest discover -s tests -v` prüfen. Bei einer neuen Basis
zuerst prüfen, wie Armbian `/root/.not_logged_in_yet` einliest, dann den
Prüfwert des Erststartskripts im Personalisierungsskript anpassen.

<a id="privater-signaturschlüssel"></a>

## 🔒 Privater Signaturschlüssel

`build/keys/` wird niemals veröffentlicht. Der vorhandene TOC0-Loader ist
mit einem lokalen Experimentierschlüssel signiert. Dieser Schlüssel ist weder
für den praktischen Einsatz des bereitgestellten Release-Images erforderlich
noch darf er Teil eines GitHub-Repositories werden. Ohne ihn ist ein
bitidentischer Neubau des signierten Binaries nicht möglich. Einen Ersatzschlüssel
nicht ohne separate Analyse der Secure-Boot-Vertrauenskette verwenden.

<a id="historische-diagnosewerkzeuge"></a>

## 🗃️ Historische Diagnosewerkzeuge

Die übrigen `build/build-t95-*.sh`-Skripte und Unterlagen dokumentieren den
schrittweisen Weg über FEL, U-Boot, AC300 und ältere Kernelversuche. Sie sind
kein Update-Mechanismus für die aktuelle Server-SD. Ihre Ergebnisse und
Grenzen sind in der öffentlichen [Testmatrix](../docs/VALIDATION.md)
zusammengefasst; das vollständige Laborjournal bleibt privat.
