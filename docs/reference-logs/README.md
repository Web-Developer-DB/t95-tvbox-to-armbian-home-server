<a id="bereinigte-referenzlogs"></a>

# 📝 Bereinigte Referenzlogs

**Deutsch** | [English](README.en.md)

Diese Dateien enthalten nur die relevanten Erfolgsmeldungen aus dem T95-
Bring-up. Sie sind **keine** vollständigen Rohaufzeichnungen und wurden von
privaten Netzwerk-, Geräte- und Kontodaten bereinigt.

[🛟 Bootfehler zuordnen](../BOOT_TROUBLESHOOTING.md) · [🧭 Portierungspfad](../PORTING.md)

[`h616-fel-egon-success.log`](h616-fel-egon-success.log) · Boot-ROM/FEL, SPL und DRAM erreichen eine stabile Diagnosephase.

Erwartete Meldungen – `soc=00001823(H616)`, `eGON.BT0`, `DRAM: 2048 MiB`

[`t95-sd-linux-success.log`](t95-sd-linux-success.log) · SD-Loader, U-Boot, Kernel und Userspace starten nacheinander.

Erwartete Meldungen – `TOC0.GLH`, `Trying to boot from MMC1`, `Starting kernel`, `Armbian ... ttyS0`

`DRAM: 2048 MiB` gilt für die 2-GB-Referenzbox. [RAM-Ergebnisse beider Varianten](../VALIDATION.md#ram-v102)

Abweichungen auf einer anderen H616-Box sind erwartbar. Den letzten
übereinstimmenden Marker mit [PORTING.md](../PORTING.md) und
[BOOT_TROUBLESHOOTING.md](../BOOT_TROUBLESHOOTING.md) abgleichen.
