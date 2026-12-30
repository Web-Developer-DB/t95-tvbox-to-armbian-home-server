# T95 TV box → Armbian home server

[Deutsch](README.md) · **English** · [v1.0.2](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/releases/tag/v1.0.2)

Armbian boots from microSD. Manage the T95 over SSH from your PC, share files on your home network with Samba or play music over Bluetooth.

> [!IMPORTANT]
> **Is your board supported?** Disconnect power before opening the box.
> Compare the marking with the [board photos](#hardware-photos).
> Only `H616-T95MAX-AXP313A-V3.0` with 2 or 4 GB of RAM has been tested.
> If the marking differs or is unclear, [stop here](docs/HARDWARE_IDENTIFICATION.en.md).
> **Writing the image erases the selected USB drive.**

**[🚀 Set up the base system in 5 steps](docs/INSTALLATION.en.md)**

[Requirements and steps](#install-the-home-server) · [Add-ons](#optional-extensions) · [Daily use](docs/DAILY_USE.en.md) · [Help](docs/TROUBLESHOOTING.en.md) · [Technical reference](docs/TECHNICAL_REFERENCE.en.md) · [Test results](docs/VALIDATION.en.md#ram-v102)

<a id="-the-ssh-dashboard"></a>

## 🖥️ The T95 in action

<p align="center">
  <a href="docs/images/t95-sd-dashboard-example.png"><img src="docs/images/t95-sd-dashboard-example.png" alt="SSH dashboard from the reboot test showing SD writes, error counts, drives and USB tips" width="720"></a>
</p>

The optional [SSH dashboard](docs/SSH_DASHBOARD.en.md) shows CPU temperature, free space and microSD writes at login. This example comes from the reboot test with USB tips enabled. **Click any image to enlarge it.**

<details>
<summary>What do the SD figures and USB tips mean?</summary>

At each SSH login, `SD-Writes` shows how much has been written to the system
microSD since boot. `SD-Total` shows writes tracked for the ext4 system partition
across reboots. Both values automatically use MB, GB, or TB. The dashboard also
shows logged SD errors and free disk space. With the Samba/USB extension,
**Tips** shows `sudo usb-eject --status` to list shares and
`sudo usb-eject "NAME"` to eject a drive.

[Set up the dashboard](docs/SSH_DASHBOARD.en.md)

</details>

### Share files and play music

**Samba turns the T95 into a file server.** With the base Armbian setup, you mount USB sticks and external drives from the terminal. The Samba setup also installs and enables the USB automounter and a sharing script. When you plug in a drive with a supported filesystem, the service mounts it automatically and the script creates a separate Samba share. You can then access the files from a PC or phone on your home network. [Set up Samba and USB automount](server/samba-usb/README.en.md)

The Bluetooth player plays your music through headphones or speakers. [Set up the Bluetooth player](server/bluetooth/README.en.md)

<p align="center">
  <a href="docs/images/t95-samba-usb-demo.png"><img src="docs/images/t95-samba-usb-demo.png" alt="Test output from usb-eject showing the MEDIA exFAT share and confirmation that the drive can be unplugged" width="398"></a>
  <a href="docs/images/t95-bluetooth-demo.png"><img src="docs/images/t95-bluetooth-demo.png" alt="Bluetooth player test output with an active music service and headphones selected as MPD output" width="398"></a>
</p>

*Both demos show excerpts from tests with simulated devices. The tools print in German. The share name and Bluetooth address are examples.*

<a id="install-the-home-server"></a>

## 🚀 Set up the server

You need a Linux PC with internet access and at least 6 GB free, a USB card reader, a microSD card and an Ethernet cable to your router.
**The selected USB drive will be erased.** The internal eMMC stays unchanged.

1. [Check the board, card reader and PC](docs/INSTALLATION.en.md#1-prepare-the-hardware-and-pc)
2. [Create your personal microSD](docs/INSTALLATION.en.md#2-create-your-personal-sd-card)
3. [Start the box and find its IP address](docs/INSTALLATION.en.md#3-boot-the-box-and-find-its-network-address)
4. [Sign in over SSH and create a user](docs/INSTALLATION.en.md#4-first-ssh-login-and-normal-user)
5. [Protect the kernel and DTB before updates](docs/INSTALLATION.en.md#5-protect-the-kernel-and-dtb-before-updates)

**The base system is ready after step 5.** Keep both packages on hold during normal use. You can now install updates and [set up Samba, the dashboard or Bluetooth](#optional-extensions).

<details>
<summary>Why is step 5 required?</summary>

The kernel controls the hardware. The DTB describes your board to the kernel. A replacement can prevent boot or disable Ethernet.
[Check both package holds](docs/INSTALLATION.en.md#5-protect-the-kernel-and-dtb-before-updates). See the [release guide](docs/RELEASE.en.md#protect-kernel-and-dtb) for a planned kernel upgrade.

</details>

<details>
<summary>What does my PC need? Can I use Windows?</summary>

Use native Linux with Bash if possible. Have the matching power supply and an Ethernet cable ready. Allow about 1.6 GB in `/tmp`.
The English installer looks for removable USB readers listed as
`/dev/sdX` with `TRAN=usb`, `RM=1` and `TYPE=disk`. On Windows, the reader
must appear this way in WSL2. The installer writes a private copy with your password to the card. Choose your country, time zone and language at first login. [Check the requirements](docs/INSTALLATION.en.md#1-prepare-the-hardware-and-pc).

</details>

### The T95 on your home network

Connect the T95 to your router with an Ethernet cable. Use the T95’s IP address to [sign in over SSH](docs/INSTALLATION.en.md#4-first-ssh-login-and-normal-user). The [SSH screenshot](docs/TECHNICAL_REFERENCE.en.md#example-ssh-session) shows Armbian with network addresses redacted.

<p align="center">
  <a href="docs/images/t95-network-overview-en.svg"><img src="docs/images/t95-network-overview-en.svg" alt="The T95 boots from microSD and connects to the router over Ethernet. PCs and mobile devices use SSH and Samba. USB storage is optional." width="380"></a>
  <a href="docs/images/t95-ssh-status-redacted.png"><img src="docs/images/t95-ssh-status-redacted.png" alt="Redacted Armbian login showing the kernel, network, temperature and memory usage" width="415"></a>
</p>

<a id="hardware-photos"></a>

## 📷 Hardware photos

Disconnect all power before opening the box. **Look for `H616-T95MAX-AXP313A-V3.0`**
on the connector side above the heatsink. Compare it with your PCB;
the case name alone is insufficient.

<p>
  <a href="docs/images/t95-board-connectors.jpg"><img src="docs/images/t95-board-connectors.jpg" alt="Unchanged original connector-side photo; PCB marking above the heatsink" width="320" align="top"></a>
  <a href="docs/images/t95-board-identification.png"><img src="docs/images/t95-board-identification.png" alt="AI-assisted detail: PCB marking H616-T95MAX-AXP313A-V3.0 highlighted with a rectangle and arrow" width="480" align="top"></a>
</p>

**Click either image to enlarge it.** The AI-assisted detail highlights the PCB
marking. Use the unchanged original photo as the reference for hardware inspection.

<details>
<summary>📷 Show more hardware photos</summary>

<p>
  <a href="docs/images/t95-board-memory.jpg"><img src="docs/images/t95-board-memory.jpg" alt="Original memory side of the PCB" width="200"></a>
  <a href="docs/images/t95-box-top.jpg"><img src="docs/images/t95-box-top.jpg" alt="T95 case from above" width="200"></a>
  <a href="docs/images/t95-case-bottom-redacted.jpg"><img src="docs/images/t95-case-bottom-redacted.jpg" alt="Case underside with individual sticker covered" width="200"></a>
</p>

Click to enlarge originals. EXIF/GPS data was removed and individual stickers are covered.

</details>

> [!WARNING]
> **Only the `H616-T95MAX-AXP313A-V3.0` board is verified for this image.**
> For a different or unidentified board, stop here and use the
> [hardware identification guide](docs/HARDWARE_IDENTIFICATION.en.md) and [developer path](docs/PORTING.en.md).

**Exact match?** [Continue with PC preparation](docs/INSTALLATION.en.md#1-prepare-the-hardware-and-pc).

<a id="optional-extensions"></a>
<a id="daily-use"></a>
<a id="-what-can-the-home-server-do"></a>

## 🧭 Guides and help

**Already started?** [Find the T95 on Ubuntu](docs/INSTALLATION.en.md#ubuntu-find-the-t95-directly) · [Open the router on Windows](docs/INSTALLATION.en.md#windows-open-the-router) · [Reconnect or shut down](docs/DAILY_USE.en.md) · [Troubleshoot](docs/TROUBLESHOOTING.en.md)

Choose any of these after step 5.

- **[Samba and USB](server/samba-usb/README.en.md)** – Share files on the home network and automatically mount and share supported USB drives. The recommended setup stores the fixed `T95-DATA` share on the system SD. [Safely eject USB drives](server/samba-usb/README.en.md#safely-eject-usb-storage)
- **[SSH dashboard](docs/SSH_DASHBOARD.en.md)** – See SD writes, free space and logged SD errors at login.
- **[Bluetooth music player](server/bluetooth/README.en.md)** – [Pair headphones](docs/BLUETOOTH_CHEATSHEET.en.md#connect-new-headphones-for-the-first-time) and [play your own music](docs/MUSIKPLAYER_CHEATSHEET.en.md).
- **[Dashboard and Bluetooth together](server/setup/README.en.md)** – Set up both in one menu. Samba has its own guide.
- **[Back up or restore the SD](docs/BACKUP.en.md)** – Reserve space for the whole card. Back up USB and eMMC files separately.
- **[Understand eMMC data storage](docs/TECHNICAL_REFERENCE.en.md#emmc-as-an-internal-data-drive)** – See the layout and measurements of the reference system. Using eMMC requires separate backup, partitioning and mounting.

<a id="install-other-applications"></a>

Find more ARM64 applications in the [Armbian software catalogue](https://docs.armbian.com/software/). Select software in [`armbian-config`](https://docs.armbian.com/config/). Keep the kernel and DTB holds in place.

<a id="what-works"></a>
## ✅ What works?

| Feature | Status |
| --- | --- |
| microSD boot, Ethernet, SSH and shutdown | ✅ Tested |
| Samba, USB drives and VLC over SMB | Optional · reference setup tested, new USB handling partially verified |
| SSH dashboard and Bluetooth music player | ✅ Tested; optional setup |
| eMMC as data storage | ✅ Tested; separate preparation |
| Armbian boot from eMMC | 🚫 Unsupported; use microSD |
| Wi-Fi, HDMI as a server function, infrared | ❔ Not tested |

For the new USB management, Samba reading and writing, ejection and reinsertion
of an exFAT drive were confirmed on the T95. Other filesystems and multiple
simultaneous drives still need testing. [Validation](docs/SAMBA_USB_AUDIT.en.md)

Reference system: Armbian 26.8.4, Debian 13 and kernel `6.18.48-current-sunxi64`.
Ethernet runs at 100 Mbit/s, measured at about 11–12 MB/s. [Test evidence](docs/VALIDATION.en.md)

[RAM detection was verified for both sizes](docs/VALIDATION.en.md#ram-v102). The new first-login menu was tested on the 2 GB box. [A complete run of this guide](docs/VALIDATION.en.md#installation-guide-acceptance) is pending.

<details>
<summary>Which version goes on the PC and which on the T95?</summary>

<a id="source-versions"></a>

## 🛠️ Source versions

| Component | Source |
| --- | --- |
| 2 GB and 4 GB RAM | [Release `v1.0.2`](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/releases/tag/v1.0.2) |
| English installer | `install-t95-v1.0.2.sh` includes the helpers from tag `v1.0.2` |
| Documentation and optional server modules | `main` |
| Local server-module checkout on the T95 | `main`; see [setup guide](server/setup/README.en.md#local-checkout) |

Download the base image as a release asset. The PC tools are tied to the release. The T95 modules follow `main` and may change after the release. Use the commands in each guide and keep the sources separate.

</details>

<a id="documentation-and-developer-path"></a>

## 📚 Documentation and developer path

| Task | Start here |
| --- | --- |
| Understand hardware and changes | [Technical reference](docs/TECHNICAL_REFERENCE.en.md), [Armbian changes](docs/CHANGES_FROM_ARMBIAN.en.md) |
| Inspect release layout or deliberate kernel updates | [Release handbook](docs/RELEASE.en.md) |
| Investigate another H616 board | [Porting](docs/PORTING.en.md), [UART](docs/UART_BRINGUP.en.md), [boot diagnostics](docs/BOOT_TROUBLESHOOTING.en.md) |
| Build or publish an image | [Build chain](build/README.en.md), [publishing](docs/PUBLISHING.en.md), [release text](docs/GITHUB_RELEASE_NOTES.en.md) |

UART is the diagnostic path for porting and early boot failures. Prepare a
**3.3 V TTL adapter** before those tasks; never connect 5 V TTL or RS-232.
Hardware details and wiring belong to the developer path.

<a id="project-and-boundaries"></a>

## ℹ️ Project and boundaries

This private project began with an Android installation classified or
suspected as BadBox-affected. The SD conversion does not use Android as its
operating system or trust source. It does not automatically clean or remove
Android eMMC.

Keep personal images, backups, credentials, and raw diagnostic captures
private. An SD backup excludes separate USB/eMMC data. The [test matrix](docs/VALIDATION.en.md#dashboard-and-bluetooth) includes the dashboard and Bluetooth results.

<a id="license"></a>

## 📄 License

No repository license has been selected yet. Before redistribution, review
the project license and adopted upstream licenses. Existing Armbian license
notices remain in place.

<details>
<summary>🔗 Earlier section links</summary>

<a id="uart-before-porting"></a><a id="uart-diagnostics-with-rp2040-zero"></a><a id="developer-build-and-porting"></a>

[Porting / UART](docs/PORTING.en.md)

<a id="end-user-quick-start"></a><a id="one-script-installation"></a><a id="required-after-the-first-ssh-login-hold-the-kernel-and-dtb"></a><a id="manual-installation"></a>

[Installation](docs/INSTALLATION.en.md)

<a id="optional-next-step-samba-file-server-and-usb-automount"></a><a id="samba-and-usb-file-server"></a>

[Samba / USB](server/samba-usb/README.en.md)

<a id="requirements"></a>

[Developer reference](build/README.en.md)

<a id="armbian-baseline-and-t95-changes"></a><a id="verified-status"></a><a id="emmc-as-an-internal-data-drive"></a>

[Technical reference](docs/TECHNICAL_REFERENCE.en.md)

<a id="security-backups-and-updates"></a>

[Backup](docs/BACKUP.en.md)

</details>
