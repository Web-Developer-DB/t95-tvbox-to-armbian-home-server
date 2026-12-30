<a id="hardware-identification-before-the-first-boot-test"></a>

# 🔎 Hardware identification before the first boot test

[Deutsch](HARDWARE_IDENTIFICATION.md) | **English**

> [!IMPORTANT]
> Disconnect power before opening the box. Compare the marking with the [board photos](../README.en.md#hardware-photos). If the marking differs or is unclear, **stop and do not use the release image**.

**Confirmed `H616-T95MAX-AXP313A-V3.0` with 2 or 4 GB?** [Continue with step 1](INSTALLATION.en.md#1-prepare-the-hardware-and-pc). The inventory below is for porting.

Photograph the open board in good light and record the exact PCB marking.
Component markings are more important than the product name on the case.

[🧭 Porting path](PORTING.en.md) · [🔌 Prepare UART](UART_BRINGUP.en.md)

The reference values are from the **2 GB box**. [RAM detection for 2 GB and 4 GB in v1.0.2](VALIDATION.en.md#ram-v102)

| Identify | 2 GB reference and checks |
| --- | --- |
| **SoC** · chip marking and stock log | Allwinner H616<br>Recheck – H618/H616 variants |
| **RAM** · marking on every DRAM chip | 2 GiB DDR3<br>Recheck – type, size, clock, TPR values |
| **PMIC** · marking, bus, address | AXP313A, `0x36`<br>Recheck – rails and voltage |
| **UART** · GND, TX, voltage level | UART0, 3.3 V TTL<br>Recheck – pin position and baud rate |
| **Boot media** · SD/eMMC markings | SD `mmc0`, eMMC `mmc2`<br>Recheck – controller order |
| **Ethernet** · PHY, magnetics, reset/clock | AC300/RMII<br>Recheck – PHY address/interface |

Before making changes, capture a stock boot log and create a read-only backup
of the original firmware. They may provide DRAM, PMIC, and DTB clues.

> [!WARNING]
> Never connect 5 V TTL or RS-232 to UART pads. Identify GND first, then
> connect only `Box TX → adapter RX` and GND. Leave the box RX disconnected
> for capture-only operation at first.
