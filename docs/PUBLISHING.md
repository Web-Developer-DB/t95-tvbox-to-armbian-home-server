<a id="github-veröffentlichungscheckliste"></a>

# 🌐 GitHub-Veröffentlichungscheckliste

**Deutsch** | [English](PUBLISHING.en.md)

Diese Checkliste trennt öffentliche Werkzeuge und Dokumentation von
forensischen Daten, privaten Artefakten und personalisierten Systemzuständen.

| Phase | Was muss feststehen? |
| --- | --- |
| 🔎 [Quellsatz prüfen](#öffentlicher-quellsatz) | Nur freigegebene Dateien; private Images und Schlüssel bleiben lokal |
| 📦 [Release-Assets prüfen](#freigabe-des-release-assets) | Härtung, Prüfsummen und dokumentierte Hardwareabnahme |
| 🌐 [Veröffentlichen](#dokumentation-und-releasebeschreibung-synchron-veröffentlichen) | Merge → Tag → Entwurf → Veröffentlichung → Downloadprüfung |

**Ausführungsort:** Linux-PC, lokale Repository-Kopie; für Maintainer. Pfade und private Eingaben vor dem Ausführen anpassen.

<a id="öffentlicher-quellsatz"></a>

## 📁 Öffentlicher Quellsatz

Zum öffentlichen Quellstand gehören die folgenden geprüften Dateien.

- `README.md`, `README.en.md` und `.gitignore`
- Anleitungen unter `docs/` einschließlich der [Backup-Anleitung](BACKUP.md) und der bereinigten Fotos, Screenshots und Grafiken unter `docs/images/`
- Freigegebene Skripte und Patches unter `build/` und `tools/` einschließlich Härtung und Personalisierung, Servermodule unter `server/` und die zugehörigen Tests einschließlich `tests/`
- Eine vom Maintainer gewählte `LICENSE`, sobald die Lizenzfrage geklärt ist

Die sieben Dateien aus `release-assets/v1.0.2/` werden ausschließlich als **Release-Assets** hochgeladen. Persönliche Backup-Abbilder bleiben lokal.

**Dokumentation prüfen.** In beiden Sprachen den Einstieg, die fünf Installationsschritte, die optionalen Module und die Rücksprünge prüfen. Relative Links, Bilder und bisherige Abschnittsanker einbeziehen. Die PC-Werkzeuge gehören zum Release, die aktuellen Servermodule zu `main`.

Nach Änderungen unter `server/samba-usb/` das Modulmanifest aktualisieren. Das gilt auch für Markdown-Dateien. Anschließend die [Samba-Veröffentlichungscheckliste](../server/samba-usb/docs/GITHUB-PUBLISH.md) durchgehen.

```bash
(cd server/samba-usb && sha256sum -c MANIFEST.sha256)
```

Vor dem ersten Push in einer frischen Kopie prüfen:

```bash
git status --ignored
git ls-files
rg -n -i 'password|passwd|authorized_keys|private key|BEGIN.*PRIVATE' .
```

Treffer dürfen nur die Härtungsbeschreibung, Platzhalter und Hinweise auf den
ausgeschlossenen TOC0-Signaturschlüssel betreffen. Es dürfen keine persönlichen
Benutzernamen, lokalen Projektpfade, Passwörter, private Schlüssel, SSH-
Hostschlüssel, IP-/MAC-Aufzeichnungen oder personalisierte Image-Dateien
enthalten sein.

<a id="niemals-veröffentlichen"></a>

## 🔒 Niemals veröffentlichen

- `build/keys/`, `backups/`, `captures/`, `evidence/`, `Archiv/`, `.agents/`,
  `.codex/`, `AGENTS.md`, `T95_Armbian.txt` und private Laborjournale;
- `build/work/`, `build/sources/`, historische `build/artifacts/`,
  Image-Downloads, Rohimages und jede mit einem individuellen Passwort
  personalisierte Image-Datei samt `.t95-provisioned-manifest`;
- eMMC- oder SD-Backups nach Ersteinrichtung: Sie können Accounts,
  Hostschlüssel und private Konfiguration enthalten.

Die `.gitignore` schützt vor üblichen Versehen, ersetzt aber nicht die
Prüfung von `git status --ignored`.

<a id="freigabe-des-release-assets"></a>

## ✅ Freigabe des Release-Assets

Die [Paketierung für v1.0.2](RELEASE.md#öffentliche-release-assets-erzeugen)
erzeugt die sieben Dateien. Eine frische Projektkopie benötigt Archiv und
Metadaten der Preview 1 lokal oder über GitHub. Das Skript behält den
XZ-Datenstrom bei und prüft Loader, DTB, Rohimage und generisches Dateisystem.
Bei einem neuen Basisdateisystem den vollständigen Härtungsaudit gegen die
private Quelle gemäß [Build-Anleitung](../build/README.md) wiederholen.

Vor dem Hochladen im Projektordner prüfen.

```bash
python3 -m unittest discover -s tests -v
cd release-assets/v1.0.2
sha256sum -c SHA256SUMS
xz -t *.img.xz
bash install-t95-v1.0.2.sh --version
```

Für einen Offline-Test `bash install-t95-v1.0.2.sh --local .` starten und
bei der Schreibfrage Enter drücken. Persönliche Kopien außerhalb des
Upload-Ordners aufbewahren.

<a id="dokumentation-und-releasebeschreibung-synchron-veröffentlichen"></a>

## 🌐 Dokumentation und Releasebeschreibung synchron veröffentlichen

1. [Testumfang](VALIDATION.md#ram-v102), Lizenzen und Release-Text auf
   [Englisch](GITHUB_RELEASE_NOTES.en.md) und [Deutsch](GITHUB_RELEASE_NOTES.md)
   prüfen. Die SHA-256 des Installers muss in allen Befehlen übereinstimmen.
2. Den geprüften Release-Branch in `main` übernehmen. Den neuen Tag `v1.0.2`
   auf den geprüften Stand setzen. Preview-Tag und bisherige Releases erhalten.
3. Für `v1.0.2` einen GitHub-Release-Entwurf anlegen. Die englische Überschrift
   als Titel und den folgenden Text als Beschreibung verwenden. Die Sprachwahl oberhalb der Überschrift bleibt im Repository.
   **Alle sieben Dateien** aus `release-assets/v1.0.2/` einzeln anhängen.
   Die [Dateiliste](RELEASE.md#öffentliche-release-assets-erzeugen) dient
   zur Kontrolle. Die Version ist als reguläres Release vorgesehen.
4. Nach Veröffentlichung die Dateien in einen leeren Ordner herunterladen
   und `SHA256SUMS` prüfen. Den öffentlichen Befehl als normaler Benutzer
   testen und vor dem Schreiben abbrechen. Beide Anleitungen, Hardwarefotos
   und Testbericht öffnen. Die öffentlichen Downloadlinks funktionieren
   erst nach der Freigabe.

<a id="lizenz--und-upstream-prüfung"></a>

## 📄 Lizenz- und Upstream-Prüfung

Vor Veröffentlichung eine passende Lizenz auswählen und Lizenzpflichten von
Armbian, Linux, TF-A, U-Boot und übernommenen Patchanteilen separat prüfen.
Dieses Dokument ist keine Rechtsberatung.
