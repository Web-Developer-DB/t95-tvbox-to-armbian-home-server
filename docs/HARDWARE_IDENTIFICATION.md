<a id="hardware-identifikation-vor-dem-ersten-boottest"></a>

# 🔎 Hardware-Identifikation vor dem ersten Boottest

**Deutsch** | [English](HARDWARE_IDENTIFICATION.en.md)

> [!IMPORTANT]
> Trenne die Box vor dem Öffnen vom Strom. Vergleiche den Aufdruck mit den [Platinenfotos](../README.md#hardware-fotos). Bei unklarer oder abweichender Kennzeichnung **anhalten und das Release-Image nicht einsetzen**.

**`H616-T95MAX-AXP313A-V3.0` mit 2 oder 4 GB bestätigt?** [Weiter mit Schritt 1](INSTALLATION.md#1-hardware-und-pc-vorbereiten). Die folgende Bestandsaufnahme ist für die Portierung gedacht.

Fotografiere die geöffnete Platine bei gutem Licht und notiere den exakten
PCB-Aufdruck. Bauteilmarkierungen sind wichtiger als Gehäusenamen.

[🧭 Portierungspfad](PORTING.md) · [🔌 UART vorbereiten](UART_BRINGUP.md)

Die Referenzwerte stammen von der **2-GB-Box**. [RAM-Erkennung für 2 und 4 GB in v1.0.2](VALIDATION.md#ram-v102)

| Ermitteln | 2-GB-Referenz und Prüfbedarf |
| --- | --- |
| **SoC** · Chipaufdruck und Stock-Log | Allwinner H616<br>Neu prüfen – H618-/H616-Varianten |
| **RAM** · Aufdruck aller DRAM-Chips | 2 GiB DDR3<br>Neu prüfen – Typ, Größe, Takt, TPR |
| **PMIC** · Aufdruck, Bus, Adresse | AXP313A, `0x36`<br>Neu prüfen – Rails und Spannung |
| **UART** · GND, TX, Pegel | UART0, 3,3-V-TTL<br>Neu prüfen – Pinlage und Baudrate |
| **Bootmedien** · SD/eMMC-Aufdruck | SD `mmc0`, eMMC `mmc2`<br>Neu prüfen – Controller-Reihenfolge |
| **Ethernet** · PHY, Magnetics, Reset/Clock | AC300/RMII<br>Neu prüfen – PHY-Adresse/Interface |

Vor Änderungen einen Stock-Bootlog und ein read-only-Backup der
Original-Firmware anlegen. Sie können DRAM-, PMIC- und DTB-Hinweise liefern.

> [!WARNING]
> Nie 5-V-TTL oder RS-232 an UART-Pads anschließen. Erst GND bestimmen, dann
> nur `Box-TX → Adapter-RX` und GND verbinden. RX der Box bleibt für reine
> Aufnahmen zunächst unverbunden.
