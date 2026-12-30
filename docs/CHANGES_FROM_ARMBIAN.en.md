<a id="change-inventory-armbian-base--t95"></a>

# 📋 Change inventory: Armbian base → T95

[Deutsch](CHANGES_FROM_ARMBIAN.md) | **English**

[Changes by ID](#change-matrix) · [RAM detection](#change-ram) · [Installer](#change-release) · [Technical reference](TECHNICAL_REFERENCE.en.md) · [Home](../README.en.md)

Two steps explain v1.0.2. Patch 0004 extends RAM detection in U-Boot. The release reuses the tested preview image and ships the English installer. The [build guide](../build/README.en.md) documents prerequisites and reproducibility limits.

<a id="pinned-baseline"></a>

## 📌 Pinned baseline

- **Distribution** · Armbian 26.8.4, Debian 13 (Trixie)
- **Reference board** · Tanix TX6s / AXP313
- **Input image** · `Armbian_26.8.4_Tanix-tx6s-axp313_trixie_current_6.18.48_minimal.img.xz`
- **Input SHA-256** · `f08a37afef45bca2b2a727b2d5e48d1d7521ff533f7ebc0ec03f52ada677870c`
- **Kernel** · `6.18.48-current-sunxi64`
- **U-Boot** · v2024.04, `25049ad560826f7dc1c4740883b0016014a59789`
- **TF-A** · v2.10, `b6c0948400594e3cc4dbb5a4ef04b815d2675808`
- **Target board** · `H616-T95MAX-AXP313A-V3.0`
- **Supported boot medium** · microSD; eMMC boot is not supported

`build/prepare-t95-tanix-6.18-source.sh` verifies this input by fixed SHA-256.
Images and build artifacts remain local or are supplied only as GitHub release
assets.

<a id="change-matrix"></a>

## 📋 Change matrix

Choose a stable ID for the files, rationale and evidence.

| ID | Change | Goal |
| --- | --- | --- |
| [BASE](#change-base) | Input | Verify hashes |
| [BOOT](#change-boot) | Boot path | Verify startup |
| [TFA](#change-tfa) | BL31 | Check handoff |
| [DTB](#change-dtb) | Board data | Identify T95 |
| [ENV](#change-env) | Boot options | Find rootfs |
| [AXP313](#change-axp313) | DRAM timing | Initialize RAM |
| [RAM](#change-ram) | Patch 0004 | Detect 2 / 4 GiB |
| [AC300](#change-ac300) | Ethernet | Enable LAN |
| [KMOD](#change-kmod) | Drivers | Keep kernel |
| [HARDEN](#change-harden) | Hardening | Remove credentials |
| [RELEASE](#change-release) | Installer | Prepare card |
| [SAMBA](#change-samba) | USB module | Share files |
| [PORTING](#change-porting) | Porting | Check board |

<a id="change-base"></a>

### BASE · Input

The preparation script extracts the image offline and checks the image and root filesystem hashes so each build starts from the same input.

- **Baseline** · verified Tanix image
- **Files** · [`prepare-t95-tanix-6.18-source.sh`](../build/prepare-t95-tanix-6.18-source.sh)
- **Check when porting** · image version, layout, rootfs hash
- **Evidence** · `sha256sum`, `e2fsck -fn`

[Back to overview](#change-matrix)

<a id="change-boot"></a>

### BOOT · Boot path

The eGON/FEL reference runs entirely in RAM. Together with the optional T95 TOC0/U-Boot loader, it lets you verify startup from Boot ROM through U-Boot in stages.

- **Baseline** · generic Allwinner path
- **Files** · [`0001-t95-axp313-h616-fel-bringup.patch`](../build/patches/0001-t95-axp313-h616-fel-bringup.patch), [`build-h616-fel-egon.sh`](../build/build-h616-fel-egon.sh) · historical [`build-t95-ac300-ext4boot.sh`](../build/build-t95-ac300-ext4boot.sh)
- **Check when porting** · SoC, Boot ROM contract, SD offset, DRAM
- **Evidence** · eGON/TOC0 header, UART banner

[Back to overview](#change-matrix)

<a id="change-tfa"></a>

### TFA · BL31

The build pairs the matching BL31 firmware with T95 U-Boot for a reliable handoff between boot stages.

- **Baseline** · matching TF-A
- **Files** · [`fetch-h616-porting-sources.sh`](../build/fetch-h616-porting-sources.sh), [`build-h616-fel-egon.sh`](../build/build-h616-fel-egon.sh)
- **Check when porting** · SoC platform, BL31 compatibility
- **Evidence** · pinned commit, artifact hash

[Back to overview](#change-matrix)

<a id="change-dtb"></a>

### DTB · Board data

The T95 name identifies the correct device tree while preserving H616 and AC300 compatibility. Setting both DCDC3 limits to 1,360,000 µV prevents Linux from lowering DRAM voltage.

- **Baseline** · Tanix TX6s/AXP313 DTB
- **Files** · [`build-t95-tanix-6.18-dtb.sh`](../build/build-t95-tanix-6.18-dtb.sh)
- **Check when porting** · board, PHY address, MDIO, clocks, reset, DRAM rail
- **Evidence** · DTS/DTB inspection, `fdtget`, hash, two cold boots

[Back to overview](#change-matrix)

<a id="change-env"></a>

### ENV · Boot options

The boot environment selects the T95 DTB, serial console and ext4 root filesystem. The tested diagnostic parameters remain active.

- **Baseline** · generic boot selection
- **Files** · [`assemble-t95-tanix-6.18-ext4-image.sh`](../build/assemble-t95-tanix-6.18-ext4-image.sh) and generated `armbianEnv.txt`
- **Check when porting** · kernel path, root UUID, console
- **Evidence** · environment hash, UART log

[Back to overview](#change-matrix)

<a id="change-axp313"></a>

### AXP313 · DRAM timing

SPL initializes DDR3 on the 2 GB reference board at 600 MHz. Both SPL and the Linux DTB set AXP313A DCDC3 to 1.36 V to keep the voltage stable after handoff to Linux.

- **Baseline** · board-specific SPL/DRAM
- **Files** · [`0001-t95-axp313-h616-fel-bringup.patch`](../build/patches/0001-t95-axp313-h616-fel-bringup.patch), [`build-t95-tanix-6.18-dtb.sh`](../build/build-t95-tanix-6.18-dtb.sh)
- **Check when porting** · RAM, PMIC, voltage, frequency
- **Evidence** · `DRAM: 2048 MiB`, two `fdtget` values of `1360000`, cold boot (2 GB reference board). [Both RAM variants](#change-ram)

[Back to overview](#change-matrix)

<a id="change-ram"></a>

### RAM · Patch 0004

For H616 with TOC0 and AArch64, patch 0004 raises the U-Boot v2024.04 probe ceiling from 2 to 4 GiB. U-Boot passes the detected size to Linux. The signed SPL, TF-A, device trees and Linux partition remain byte-identical. [Preview build](../build/README.en.md#ram-v102)

- **Baseline** · Generic v1.0.1 image with no eGON RAM size in the TOC0 header
- **Files** · [`0004-t95-h616-toc0-ram-probe.patch`](../build/patches/0004-t95-h616-toc0-ram-probe.patch), [`build-t95-4gib-preview.sh`](../build/build-t95-4gib-preview.sh)
- **Check when porting** · TOC0, architecture and detected capacity for each RAM variant
- **Evidence** · [v1.0.2 measurements](VALIDATION.en.md#ram-v102) on both 2 GB and 4 GB boards

[Back to overview](#change-matrix)

<a id="change-ac300"></a>

### AC300 · Ethernet

AC300 EPHY/RMII pre-initialization and the PHY description in the DTB enable `end0`, the Ethernet link and DHCP.

- **Baseline** · Ethernet not guaranteed
- **Files** · [`0002-t95-ac300-preinit-command.patch`](../build/patches/0002-t95-ac300-preinit-command.patch) and T95-DTB
- **Check when porting** · PHY, reset, clock, MAC, MDIO, link
- **Evidence** · kernel log, DHCP, `iperf3`

[Back to overview](#change-matrix)

<a id="change-kmod"></a>

### KMOD · Drivers

The final 6.18 build reuses the existing kernel and driver. Experimental initramfs and driver versions are for diagnostics only.

- **Baseline** · standard userspace
- **Files** · historical compatibility in [`0003-linux-6.12-ac300-phy-compat.patch`](../build/patches/0003-linux-6.12-ac300-phy-compat.patch) · 6.18 uses the existing driver path
- **Check when porting** · ABI, modules, initramfs order
- **Evidence** · `modinfo`, UART log

[Back to overview](#change-matrix)

<a id="change-harden"></a>

### HARDEN · Hardening

Hardening locks root, removes existing host keys, empties `machine-id` and cleans free blocks. The box generates new host keys before starting `sshd`. This keeps local credentials out of the public image.

- **Baseline** · raw image not public entry point
- **Files** · [`harden-t95-release-image.sh`](../build/harden-t95-release-image.sh), [`audit-t95-generic-release-image.sh`](../build/audit-t95-generic-release-image.sh)
- **Check when porting** · rerun for every image update
- **Evidence** · manifest, audit, secret scan

[Back to overview](#change-matrix)

<a id="change-release"></a>

### RELEASE · Installer

[Packaging v1.0.2](../build/README.en.md#package-v102) verifies `v1.0.2-4gib-preview.1` and keeps the XZ archive byte-identical. The release includes a manifest and checksums.

For [installation](INSTALLATION.en.md), download `install-t95-v1.0.2.sh`. The English installer is built from [`install-t95-release.sh`](../tools/install-t95-release.sh) and bundles three helpers. [`provision-t95-release-image.sh`](../tools/provision-t95-release-image.sh) personalizes the local copy, [`t95-first-login.sh`](../tools/t95-first-login.sh) handles first login and [`write-t95-provisioned-image-to-sd.sh`](../tools/write-t95-provisioned-image-to-sd.sh) writes the personal copy to the card.

The historical writer [`write-t95-release-image-to-sd.sh`](../tools/write-t95-release-image-to-sd.sh) rejects public images with a locked root account (`generic_root_locked`).

- **Baseline** · no image in Git
- **Files** · [`create-t95-release-asset.sh`](../build/create-t95-release-asset.sh) → [`package-t95-v1.0.2.sh`](../build/package-t95-v1.0.2.sh)
- **Check when porting** · target card via `lsblk`, removable SD only
- **Evidence** · SHA-256, size/TOC0/ext4 checks

[Back to overview](#change-matrix)

<a id="change-samba"></a>

### SAMBA · USB module

The optional Samba module mounts USB drives automatically and shares files on the network. Install it once Linux and networking are stable.

- **Baseline** · not part of the minimal image
- **Files** · [`server/samba-usb/`](../server/samba-usb/README.en.md)
- **Check when porting** · package, mounts, user, filesystem
- **Evidence** · installation/restore checks · [USB test status](../server/samba-usb/docs/RESTORE-CHECKLIST.en.md)

[Back to overview](#change-matrix)

<a id="change-porting"></a>

### PORTING · Porting

The public host tools support initial tests on other H616 boards before writing to SD or eMMC. You can use your own key for a custom TOC0 test.

- **Baseline** · no Armbian image change
- **Files** · [`PORTING.en.md`](../docs/PORTING.en.md), [`setup-h616-porting-host.sh`](../build/setup-h616-porting-host.sh), [`fetch-h616-porting-sources.sh`](../build/fetch-h616-porting-sources.sh), [`build-h616-toc0-test.sh`](../build/build-h616-toc0-test.sh)
- **Check when porting** · UART, FEL, Secure Boot, real board data
- **Evidence** · host check, commits, eGON manifest, UART log

[Back to overview](#change-matrix)

<a id="unchanged-components"></a>

## ℹ️ Unchanged components

- Debian/Armbian userspace and verified 6.18 kernel are the base; final 6.18
  does not need a kernel rebuild.
- Public release generation does not read or overwrite eMMC; after boot it may
  be used as a separate ext4 data drive.
- USB, rootfs structure, and standard packages are not replaced for Samba or
  Ethernet. Samba is an optional post-installation.
- No captures, backups, raw images, individual hardware IDs, or private keys
  belong in the public repository.

<a id="port-another-h616-board"></a>

## 🧭 Port another H616 board

1. Record version, kernel, partition layout, and rootfs hash (`BASE`).
2. Isolate TOC0, SD offset, DRAM, and PMIC first (`BOOT`, `TFA`, `AXP313`, [`RAM`](#change-ram)).
3. Adapt only confirmed DTB data; compare PHY/reset/clocks/UART/root path with
   UART logs and board evidence (`DTB`, `ENV`).
4. Test AC300/RMII and link before changing initramfs or Samba (`AC300`,
   `KMOD`).
5. Audit every release offline; add local passwords only after downloading and
   before writing your own SD card (`HARDEN`, `RELEASE`).

Change only the failed layer. A new kernel or eMMC write is never a substitute
for missing hardware evidence.

<a id="script-markers-and-maintenance"></a>

## 🔄 Script markers and maintenance

`ARMBIAN-BASE` marks an unchanged Armbian step, `T95-CHANGE` a project-specific
change, and `PORTING-NOTE` a value to re-check on other hardware. For every new
Armbian release, update the relevant baseline, IDs, evidence, build/audit/
secret/link checks, then commit manifest, README, and this inventory together.
