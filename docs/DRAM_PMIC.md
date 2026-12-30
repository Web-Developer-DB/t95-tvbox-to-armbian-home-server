<a id="dram-und-pmic-werte-ermitteln-nicht-raten"></a>

# ⚡ DRAM und PMIC: Werte ermitteln, nicht raten

**Deutsch** | [English](DRAM_PMIC.en.md)

Für die **2-GB-Referenzbox** (`H616-T95MAX-AXP313A-V3.0`) sind 2 GiB DDR3, 600 MHz und AXP313A-DCDC3 mit 1,36 V belegt. Bei anderen Platinen die Werte neu bestimmen.

[Die RAM-Tests für v1.0.2](VALIDATION.md#ram-v102) zeigen beide Speichergrößen. [Patch 0004](CHANGES_FROM_ARMBIAN.md#change-ram) erweitert die Erkennung in U-Boot. Die folgenden Werte beschreiben die ursprüngliche DRAM-Initialisierung.

Im stabil getesteten Release `v1.0.1` setzen sowohl der SPL als auch der
Linux-DTB für `dcdc3` Minimum und Maximum auf `1360000` µV. Das verhindert,
dass Linux nach erfolgreichem SPL-Training die DRAM-Rail auf 1,20 V absenkt.
Die Änderung wurde mit vollständigen Kaltstarts auf zwei T95-Boxen mit der
gleichen Platinenrevision geprüft.

[🧭 Portierungspfad](PORTING.md) · [🧩 Weiter zum DTB](DTB_PORTING.md)

| T95-Parameter | Für andere Platinen prüfen |
| --- | --- |
| DDR3 und 600 MHz | tatsächlicher Typ, Breite, Kapazität, Stock-Takt |
| ODT/DRI/TPR10–12 | Stock-Log, Original-DTB/Bootdateien, Herstellerkernel |
| AXP313A bei `0x36` | PMIC-Chip, Busadresse und Regulatoren |
| DCDC3 1360 mV | DRAM-Rail anhand belastbarer Quelle |

Wenn SPL vor einer DRAM-Meldung stoppt oder die Größe unplausibel ist, nur
DRAM-/PMIC-Parameter untersuchen. Kernel, Rootfs, Ethernet und Samba sind in
dieser Stufe nicht relevant.

> [!CAUTION]
> Spannungen nicht durch Probieren erhöhen oder absenken. Ohne belastbaren
> Nachweis bei flüchtigen FEL-Tests bleiben und keine SD/eMMC beschreiben.
