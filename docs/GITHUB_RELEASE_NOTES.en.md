<a id="t95--armbian-home-server-v101"></a>
<a id="t95--armbian-home-server-v102"></a>

# T95 Armbian v1.0.2 – One Image for 2 GB and 4 GB RAM

**For the Allwinner H616 board `H616-T95MAX-AXP313A-V3.0` only.**
U-Boot detects the available RAM at boot. Both variants use the same
microSD image with Armbian 26.8.4, Debian 13 Trixie and Linux
`6.18.48-current-sunxi64`. Check the [PCB photos](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/blob/v1.0.2/README.en.md#hardware-photos)
before installing. The case label alone can be misleading.

[English guide](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/blob/v1.0.2/docs/INSTALLATION.en.md) · [Deutsche Anleitung](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/blob/v1.0.2/docs/INSTALLATION.md)

<a id="installation"></a>

## Install with one command

Use Bash on a Linux PC as a regular user with a USB microSD reader.
Check the [required tools](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/blob/v1.0.2/docs/INSTALLATION.en.md#1-prepare-the-hardware-and-pc)
first. **Writing erases the entire selected USB drive.** Keep your working
card as a backup. The internal Android eMMC stays unchanged.

```bash
t95=$(curl -fsSL 'https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/releases/download/v1.0.2/install-t95-v1.0.2.sh') && sha256sum -c <(echo 'f4ca72c4c507045278a1b32a90672f38f1df20c17b2e922413f1a81bc45a8367  -') <<< "$t95" && bash -c "$t95"
```

1. The command verifies the English installer. It downloads and checks the
   image. Root is locked in the public image. Choose a password twice to
   create a private copy. Keep that copy and its manifest private.
2. Enter **Y**, check the size, model and serial number, then type the exact
   device path. Wait for `SD card written, read back and verified.`
3. Insert the card with the T95 powered off, connect Ethernet and start it.
   Find its IP in the router. Verify the new SSH host key before signing in
   as `root`. Set up your account, then select country, time zone and language
   manually. This step skips IP geolocation.
4. Sign in as your regular user. **Before installing updates**, keep this
   board’s kernel and device tree packages on hold until replacements have
   been tested.

```bash
sudo apt-mark hold linux-image-current-sunxi64 linux-dtb-current-sunxi64
apt-mark showhold
free -h
```

<a id="v101-change-dram-stability"></a>
<a id="verified-behavior-and-limits"></a>

## What changed and what was tested

The RAM probe now checks up to 4 GiB. The signed first stage and 1.36 V DRAM
setting from v1.0.1 are unchanged. The image is byte-identical to Preview 1.
If that preview is working for you, you already have this RAM detection.
The new first-login menu applies when preparing a fresh card.

- **2 GB board** — 1.9 GiB visible. The revised installer, manual regional
  setup, SSH, reboot and clock synchronization passed.
- **4 GB board** — 3.8 GiB visible. The [community test in issue #1](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/issues/1#issuecomment-8164589784)
  confirmed cold boot, Ethernet, SSH and three successful `memtester 3700M`
  passes with the preview. The revised first-login menu was tested on the
  2 GB board.

[Validation details](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/blob/v1.0.2/docs/VALIDATION.en.md#ram-v102) · [Troubleshooting](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/blob/v1.0.2/docs/TROUBLESHOOTING.en.md)

<a id="download-files"></a>

## Downloads

For offline preparation, save `install-t95-v1.0.2.sh` and
`T95-H616-AXP313A-Armbian-26.8.4-6.18.48-v1.0.2.img.xz` in one folder.
Follow the [offline verification steps](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/blob/v1.0.2/docs/INSTALLATION.en.md#2-create-your-personal-sd-card).
`SHA256SUMS` covers the six other files. The two metadata files, U-Boot
binary and DTB are for verification and development. The image already
includes the bootloader and DTB.
