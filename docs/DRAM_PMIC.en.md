<a id="dram-and-pmic-determine-values-do-not-guess"></a>

# ⚡ DRAM and PMIC: determine values, do not guess

[Deutsch](DRAM_PMIC.md) | **English**

The **2 GB reference board** (`H616-T95MAX-AXP313A-V3.0`) uses 2 GiB DDR3 at 600 MHz and AXP313A DCDC3 at 1.36 V. Determine the values independently on other boards.

[The v1.0.2 RAM tests](VALIDATION.en.md#ram-v102) cover both capacities. [Patch 0004](CHANGES_FROM_ARMBIAN.en.md#change-ram) extends U-Boot detection. The values below describe the original DRAM initialization.

In the stable tested `v1.0.1` release, both SPL and the Linux DTB set the
`dcdc3` minimum and maximum to `1360000` µV. This prevents Linux from lowering
the DRAM rail to 1.20 V after successful SPL training. The change was verified
with complete cold boots on two T95 boxes with the same PCB revision.

[🧭 Porting path](PORTING.en.md) · [🧩 Continue to DTB](DTB_PORTING.en.md)

| T95 parameter | Verify for other boards |
| --- | --- |
| DDR3 and 600 MHz | actual type, width, capacity, and stock clock |
| ODT/DRI/TPR10–12 | stock log, original DTB/boot files, vendor kernel |
| AXP313A at `0x36` | PMIC chip, bus address, and regulators |
| DCDC3 1360 mV | DRAM rail from a reliable source |

If SPL stops before a DRAM message or reports an implausible size, investigate
only DRAM and PMIC parameters. Kernel, root filesystem, Ethernet, and Samba are
not relevant at this stage.

> [!CAUTION]
> Do not increase or decrease voltages by trial and error. Without reliable
> evidence, remain with volatile FEL tests and do not write SD or eMMC.
