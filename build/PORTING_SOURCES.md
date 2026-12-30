<a id="öffentliche-quellen-für-h616-portierung"></a>

# 📚 Öffentliche Quellen für H616-Portierung

**Deutsch** | [English](PORTING_SOURCES.en.md)

Diese Datei trennt reproduzierbare Quellen von lokalen Laborartefakten. Die
Werkzeuge laden ausschließlich in `build/sources/` und `build/work/`; beide
Verzeichnisse sind absichtlich nicht versioniert.

[🛠️ Buildkette](README.md) · [🧭 Portierungspfad](../docs/PORTING.md)

**U-Boot** · H616-SPL, eGON- und TOC0-Testloader

- Quelle · `https://github.com/u-boot/u-boot.git`
- Stand · `25049ad560826f7dc1c4740883b0016014a59789`

**TF-A** · `bl31.bin` für `sun50i_h616`

- Quelle · `https://github.com/ARM-software/arm-trusted-firmware.git`
- Stand · `b6c0948400594e3cc4dbb5a4ef04b815d2675808`

**Armbian-Tanix-Eingabe** · Referenz-Rootfs und Tanix-DTB

- Quelle · vom offiziellen Armbian-Release manuell laden
- Stand · Datei `Armbian_26.8.4_Tanix-tx6s-axp313_trixie_current_6.18.48_minimal.img.xz`
- SHA-256 `f08a37afef45bca2b2a727b2d5e48d1d7521ff533f7ebc0ec03f52ada677870c`

Die Armbian-Datei wird bewusst nicht automatisiert von einer unversionierten
Download-URL bezogen. Vor dem Ablegen unter `images/` müssen Dateiname und
Hash stimmen. Für eine neue Armbian-Version gelten Dateiname, Layout, Kernel
und Hash als neue Eingabe und müssen separat validiert werden.

Der T95-TOC0-Loader aus dem v1.0.1-Release ist ein getestetes Binärartefakt.
Sein historischer privater Signaturschlüssel ist nicht Teil dieses Repositories.
Ein eigener TOC0-Testloader ist daher nur mit einem selbst verwalteten lokalen
Schlüssel und ohne Zusage zur Secure-Boot-Kompatibilität möglich.

Für v1.0.2 dokumentiert [Patch 0004](../docs/CHANGES_FROM_ARMBIAN.md#change-ram) die erweiterte RAM-Erkennung im [Preview-Build](README.md#ram-v102).
