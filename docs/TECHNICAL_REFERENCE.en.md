<a id="technical-reference-for-the-tested-t95"></a>

# 📚 Technical reference for the tested T95

[Deutsch](TECHNICAL_REFERENCE.md) | **English**

**What would you like to know?**

- **What changed in Armbian?** [Boot chain and kernel](#armbian-baseline-and-t95-changes) · [Patches and scripts](CHANGES_FROM_ARMBIAN.en.md#change-matrix)
- **What has been tested?** [Reference measurements](#documented-measurements-and-tests) · [2 GB and 4 GB RAM](VALIDATION.en.md#ram-v102) · [Open checks](VALIDATION.en.md#installation-guide-acceptance)
- **Where are my files?** [Reference eMMC setup](#emmc-as-an-internal-data-drive) · [Choose Samba storage](../server/samba-usb/README.en.md#which-storage-location-should-i-use)
- **How do I build the image?** [Layout and release](RELEASE.en.md) · [Build and packaging](../build/README.en.md#package-v102)
- **My board is different.** Stop installation and [identify the hardware](HARDWARE_IDENTIFICATION.en.md). Developers can continue with [porting](PORTING.en.md) and [UART diagnostics](UART_BRINGUP.en.md).

Measurements describe the specific test setup. They do not set minimum requirements.

[Installation](INSTALLATION.en.md) · [Step 5 – package holds](INSTALLATION.en.md#5-protect-the-kernel-and-dtb-before-updates) · [Home](../README.en.md)

<a id="armbian-baseline-and-t95-changes"></a>

## 🧩 Armbian baseline and T95 changes

The baseline is the official Tanix TX6s/AXP313 Armbian image: Armbian 26.8.4,
Debian 13 Trixie, kernel `6.18.48-current-sunxi64`. Kernel, initramfs, and rootfs
are largely retained. A board-specific boot chain makes the T95 bootable.

<details>
<summary>Components and boot parameters – what should I check when porting?</summary>

- **Kernel and root filesystem** · The final 6.18 build reuses both from Armbian. Keep the kernel and drivers in place while porting.
- **TOC0 and U-Boot** · The T95 loader starts at byte 8192 and loads from `mmc 0:1`. Check the SoC, DRAM, PMIC and Boot ROM requirements.
- **RAM in v1.0.2** · [Patch 0004](CHANGES_FROM_ARMBIAN.en.md#change-ram) raises the U-Boot probe ceiling to 4 GiB. U-Boot detects memory size at boot.
- **TF-A and BL31** · Match TF-A to T95 U-Boot, the board and the SoC. Verify BL31 compatibility.
- **DTB** · The Tanix TX6s/AXP313 DTB gains a T95 name and AC300/RMII description. DCDC3 stays at 1.36 V. Verify regulators, PHY address, MDIO, clocks and resets on the board.
- **`armbianEnv.txt`** · Boot options select the T95 DTB, serial console, ext4 root and diagnostic parameters. Verify the kernel paths, UUID and console.
- **Ethernet** · U-Boot and the DTB prepare `end0`. Check PHY, MDIO, power, reset, MAC, link and clock for each board revision.
- **Image hardening** · Lock root, remove host keys and regenerate them before `sshd` starts. Repeat the checks on each rebuild and add credentials locally.
- **Samba and USB** · Install the separate module under `server/samba-usb/` once Linux and networking are stable.

</details>

`clk_ignore_unused nohz=off` remain provisional diagnostic/stability settings;
the long-term replacement is still open. Complete file/patch mapping and
source hashes: [change inventory](CHANGES_FROM_ARMBIAN.en.md).

For another board, use [porting](PORTING.en.md). Prepare UART **before**
experiments: 3.3 V TTL, 115200 baud, 8N1, common ground; never 5 V TTL or RS-232.
Early loader/RAM faults cannot be repaired by changing Samba or the rootfs.

<a id="tested-hardware-and-software"></a>

## 🔎 Tested hardware and software

The measurements below describe the 2 GB reference board. Release v1.0.2
also supports the 4 GB variant of the same PCB. See the [RAM test results](VALIDATION.en.md#ram-v102).

| Area | Reference |
| --- | --- |
| PCB | `H616-T95MAX-AXP313A-V3.0` |
| SoC | Allwinner H616, 4 × Cortex-A53 |
| PMIC / RAM | AXP313A / 2 GiB DRAM |
| Ethernet | Allwinner AC300 EPHY, RMII, `end0`, 100 Mbit/s full duplex |
| System storage | 128 GB microSD, `/dev/mmcblk0`; this is a tested size, not a minimum |
| Internal storage | About 32 GB eMMC, `/dev/mmcblk2`, usable as ext4 data storage |
| Distribution / kernel | Armbian 26.8.4, Debian 13 Trixie / `6.18.48-current-sunxi64` |
| DTB | `sun50i-h616-t95-axp313-tanix-6.18.dtb` |
| Boot layout | microSD, TOC0 at byte 8192, one ext4 partition from byte 4 MiB |

<a id="documented-measurements-and-tests"></a>

## ✅ Documented measurements and tests

| Test | Recorded result |
| --- | --- |
| CPU load | 4 workers for 10 minutes, about 62 °C maximum |
| microSD I/O | About 22–23 MB/s read and 21.5 MB/s write |
| eMMC I/O | About 63.8–77.4 MB/s read; no reliable write measurement |
| Network payload | About 94.5 Mbit/s, or 11–12 MB/s |
| SD boot, clean shutdown, DHCP, SSH, file access | Passed on the exact PCB |
| Samba, USB automount, safe eject/reinsert, VLC over SMB | Passed on the reference installation |
| eMMC Armbian boot | Unsuccessful; SD remains required |
| SSH dashboard | Documented steps tested and confirmed by the project maintainer on 2026-10-17 |
| Bluetooth player | Documented steps tested and confirmed by the project maintainer on 2026-10-17; separate setup |

The base image's DRAM fix was cold-boot verified on two boxes with the exact
PCB revision. The [validation matrix](VALIDATION.en.md) separates these
existing results and confirmed module steps from the remaining individual checks.

**Newer USB implementation** · Reading and writing over Samba, safe ejection and reinsertion were confirmed on the T95 with one exFAT stick. Other filesystems and multi-drive tests are pending. [Current USB checklist](../server/samba-usb/docs/RESTORE-CHECKLIST.en.md)

[Acceptance of the five-step installation guide](VALIDATION.en.md#installation-guide-acceptance) is still pending.

<a id="emmc-as-an-internal-data-drive"></a>

## 💽 eMMC as an internal data drive

The default [Samba setup](../server/samba-usb/README.en.md) stores `T95-DATA` on the system SD. The following measurements concern a separately prepared eMMC. Back it up separately from the SD.

The reference eMMC exposes about 29.1 GiB (nominal 32 GB), plus 4 MiB boot
regions `/dev/mmcblk2boot0` and `/dev/mmcblk2boot1`. Its user region was
prepared separately as:

```text
/dev/mmcblk2p1  ext4  label T95-DATA  mount /srv/T95-DATA
/srv/T95-DATA/Backup  private backup directory, not shared
/srv/T95-DATA/Share   fixed Samba share T95-DATA
```

This is a description of the reference setup, not a formatting command or a
default provided by the SD release. Using eMMC requires a separate original-
data backup, deliberate partitioning/formatting, persistent mounting, and
verification with `findmnt`/`blkid`. Each filesystem has its own UUID.
The [Samba storage guide](../server/samba-usb/README.en.md#which-storage-location-should-i-use)
explains how to select the share path after mounting. Without a mount, a
directory under `/srv/T95-DATA` still belongs to the SD filesystem.

### Performance and wear

Recorded sequential reads: about 77.4 MB/s direct eMMC, 63.8 MB/s with
`hdparm`; microSD about 23.4 MB/s read and 21.5 MB/s write. Thus eMMC reads
were approximately three times faster than that SD card. eMMC write speed
was not measured reliably. Samba throughput is limited by 100 Mbit/s Ethernet.

The eMMC health registers reported:

```text
DEVICE_LIFE_TIME_EST_TYP_A = 0x01
DEVICE_LIFE_TIME_EST_TYP_B = 0x01
PRE_EOL_INFO               = 0x01
```

Lifetime `0x01` indicates the 0–10% used-lifetime estimate; pre-EOL `0x01`
indicates a normal state. These manufacturer estimates are neither a
substitute for backups nor a guarantee of future life.

### Boot strategy

```text
microSD → T95 TOC0/U-Boot and Armbian system
eMMC    → optional separately prepared ext4 data drive
```

The unsuccessful eMMC boot attempt concerned the boot path, not a demonstrated
filesystem-health failure. The public SD route does not overwrite Android
eMMC or make it bootable. Use SD diagnostics for boot faults.

<a id="example-ssh-session"></a>

## 🖥️ Example SSH session

![Redacted example of the reference T95 SSH status](images/t95-ssh-status-redacted.png)

This is a real reference-session image with LAN/WAN/IPv6 addresses, hostname,
and login source visibly replaced by documentation values. It is not an
unchanged live capture or a promise of identical dynamic values.

[Release/layout](RELEASE.en.md) · [Validation](VALIDATION.en.md) ·
[UART diagnostics](UART_BRINGUP.en.md) · [Home](../README.en.md)

[SSH dashboard](SSH_DASHBOARD.en.md) · [Return to step 5](INSTALLATION.en.md#5-protect-the-kernel-and-dtb-before-updates)
