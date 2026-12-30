<a id="release-guide-t95-h616--axp313a"></a>

# 📦 Release guide: T95 H616 / AXP313A

[Deutsch](RELEASE.md) | **English**

Status: 2026-12-29. This **stable, hardware-specific** SD release is only for
`H616-T95MAX-AXP313A-V3.0`. It is not a universal T95 image and does not modify
Android eMMC. See [hardware photos](../README.en.md#hardware-photos).

**For setup:** [step-by-step installation](INSTALLATION.en.md).
This handbook covers release artifacts and maintenance.

<a id="release-identity"></a>

## 📋 Release identity

| Property | Value |
|---|---|
| Release channel | `v1.0.2` for both RAM variants |
| System | Armbian 26.8.4 Trixie |
| Kernel | `6.18.48-current-sunxi64` |
| Boot medium | microSD; one ext4 partition at byte 4 MiB |
| Bootloader | signed T95 TOC0 loader at byte 8192 |
| DRAM / Ethernet | 2 / 4 GiB, DCDC3 1.36 V / AC300 EPHY (`end0`, 100 Mbit/s) |
| eMMC in release path | no read or write access |

eMMC works as internal storage and may be mounted as an ext4 data drive, but
the Armbian eMMC installation/boot attempt did not succeed. microSD is the
documented supported boot path.

The hardened generic raw image is 1,535,115,264 bytes and has SHA-256
`d755d622c180c05e9cedbe6f98d16e47f6787bbb9eab8f69d46be80255545570`.
It contains no usable root password, SSH host keys, `authorized_keys`, user
directories, or `machine-id`.

Root is locked in the public download. A systemd dependency generates unique
host keys **before** `ssh.service`; Armbian's later host-key regeneration is
disabled so these keys remain in use.

Since `v1.0.1` the image keeps the AXP313A `dcdc3` regulator at 1.36 V in the Linux DTB. This
matches SPL DRAM initialization and was verified by complete cold boots on two
boxes with the exact PCB revision.

<a id="verified-status-and-boundaries"></a>

## ✅ Verified status and boundaries

UART verified TOC0 SPL, 2 GiB DRAM, AXP313/AC300 pre-initialization, ext4 boot,
kernel, systemd, `end0`, link, DHCP, and SSH. A RP2040-Zero 3.3 V TTL adapter
at 115200 baud/8N1 was used; see the
[UART adapter project](https://github.com/Web-Developer-DB/rp2040-zero-uart-adapter).

The release reuses the [tested image for both RAM variants](VALIDATION.en.md#ram-v102).
Compared with v1.0.1, only two bytes in U-Boot changed. The signed first
stage, partition table, DTB and ext4 filesystem are identical. The initial
v1.0.1 audit checked against private source credentials. The new audit
checked the generic image without those private inputs. The revised English
installer and manual language selection were tested on a 2 GB board.

Other PCB revisions, Wi-Fi, HDMI, remote control, long-term stress and
future kernel or bootloader versions require separate testing.

<a id="create-public-release-assets"></a>

## 📦 Create public release assets

Run from the repository root. The packager reads the pinned Preview 1
archive and hardening metadata locally or downloads them from GitHub.
It checks both digests, audits the raw image, extracts its loader and DTB
and bundles all three installer helpers. It preserves the original XZ bytes.
A pre-existing output directory is left intact.

```bash
bash build/create-t95-release-asset.sh v1.0.2
cd release-assets/v1.0.2
sha256sum -c SHA256SUMS
xz -t T95-H616-AXP313A-Armbian-26.8.4-6.18.48-v1.0.2.img.xz
bash install-t95-v1.0.2.sh --version
```

Upload exactly these seven files.

```text
T95-H616-AXP313A-Armbian-26.8.4-6.18.48-v1.0.2.img.xz
install-t95-v1.0.2.sh
RELEASE-MANIFEST.txt
HARDENING-METADATA.txt
T95-H616-AXP313A-u-boot-sunxi-with-spl.bin
T95-H616-AXP313A-tanix-6.18.dtb
SHA256SUMS
```

<a id="local-personalization-and-sd-writing"></a>

## 🔑 Local personalization and SD writing

The public image has locked root and no password login before personalization.
The installer asks twice for a nonempty personal password and writes only its
SHA-512 hash into the private image. Neither password nor hash is recorded in
the companion manifest.

The authoritative user path is [installation](INSTALLATION.en.md). Its
[manual alternative](INSTALLATION.en.md#manual-alternative-for-sd-preparation)
replaces SD preparation only. Use the same `v1.0.2` version of the tools
and image. Only the private copy adds manual time zone and language selection
to Armbian's first-login configuration.

Keep personal images and `.t95-provisioned-manifest` files private. The writer
requires removable USB cards, checks manifest/read-back hash, and opens neither
T95 eMMC nor FEL. After verification, insert the SD card only with the box fully off. Initial
SSH login uses root and the locally chosen password; complete Armbian first-run
setup and reconnect as a normal user afterward.

<a id="protect-kernel-and-dtb"></a>

## 🔒 Protect kernel and DTB

On the T95, hold both packages before the first update to preserve the tested kernel, board description and Ethernet configuration.

```bash
sudo apt-mark hold linux-image-current-sunxi64 linux-dtb-current-sunxi64
apt-mark showhold
uname -r
```

**For a new installation, stop here.** Check that `apt-mark showhold` lists both packages above and `uname -r` reports `6.18.48-current-sunxi64`. [Return to step 5](INSTALLATION.en.md#5-protect-the-kernel-and-dtb-before-updates) · [After installation](INSTALLATION.en.md#after-installation)

<details>
<summary>Only for a deliberate kernel and DTB upgrade – removing the holds</summary>

Before deliberate kernel/DTB changes, make a full backup, have UART ready,
remove holds, update, and retest cold boot, DTB, AC300, and networking:

```bash
sudo apt-mark unhold linux-image-current-sunxi64 linux-dtb-current-sunxi64
sudo apt update
sudo apt full-upgrade
```

</details>

The hold protects this verified state; it does not replace security assessment
or disable general Debian security updates.

<a id="rebuild-boundary"></a>

## 🛠️ Rebuild boundary

The source uses U-Boot `v2024.04`/`25049ad560826f7dc1c4740883b0016014a59789`
and TF-A `v2.10`/`b6c0948400594e3cc4dbb5a4ef04b815d2675808`. The final TOC0
loader was signed by a private experimental key that is intentionally excluded;
the hash-backed release loader is authoritative. For source/build details see
[../build/README.en.md](../build/README.en.md). On failure, rebuild SD from the
verified asset and retain UART evidence privately; do not use eMMC as repair.
