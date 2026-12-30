<a id="file-sharing-and-usb-drives-on-the-t95"></a>

# 📂 File sharing and USB drives on the T95

[Deutsch](README.md) | **English**

**Samba makes T95 files available through network shares.** Access the shares
from a PC, a phone or VLC using your Samba account.

In the base Armbian setup, you mount USB sticks, SSDs and hard drives from the
terminal. The Samba setup installs and enables the `udiskie` automounter and
the `t95-usb-share` script. When you connect a USB drive, `udiskie` automatically
mounts supported filesystems. The script creates a separate Samba share on the
home network for each mounted filesystem.

**New setup or update?** Start with the [requirements](#requirements) and [clone the repository](#prepare-the-repository). Then choose the right mode.

- **Daily use** – [Open files on PCs, phones or VLC](#client-and-vlc-access) · [Safely eject a drive](#safely-eject-usb-storage) · [Get help](docs/TROUBLESHOOTING.en.md).

The recommended setup places the fixed `T95-DATA` share on the system SD at
`/srv/t95-sd-data/Share`. It is available without a USB drive.

> [!IMPORTANT]
> **USB implementation updated 2026-10-19:** audit fixes are covered by automated
> tests. An existing-setup update and exFAT Samba read/write, eject/power-off and
> reconnection are confirmed on the T95. Other filesystem and multiple-device
> tests remain pending. [Evidence and checklist](../../docs/SAMBA_USB_AUDIT.en.md).

<a id="requirements"></a>

## 📋 Requirements

- T95 running the tested Armbian image; normal SSH user with `sudo`.
- [Kernel/DTB protection](../../docs/INSTALLATION.en.md#5-protect-the-kernel-and-dtb-before-updates) enabled; Internet for installation.
- For USB shares only, use healthy ext4, exFAT, FAT32 or NTFS storage. Existing ext4 Unix permissions still apply.
- Btrfs: one physical drive, including subvolumes. LUKS, LVM, RAID and multi-device Btrfs are outside the supported scope.
- Adequate power; externally power disks when needed.

An [SD backup](../../docs/BACKUP.en.md) is optional. Internal eMMC is not prepared
or formatted by this module.

<a id="prepare-the-repository"></a>
<a id="1-get-the-module-and-verify-its-manifest"></a>

## 1. Clone and verify the repository

This step applies to **new installations and updates**. Run the following
block in Bash on the T95 as your regular SSH user. Each run clones a fresh
copy of `main` into a new folder in your home directory.

```bash
sudo apt update &&
sudo apt install -y git &&
samba_checkout=$(mktemp -d "$HOME/t95-samba-usb.XXXXXXXX") &&
git clone --branch main --depth 1 \
  https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server.git "$samba_checkout" &&
cd -- "$samba_checkout/server/samba-usb" &&
sha256sum -c MANIFEST.sha256 &&
pwd
```

Every checksum must show `OK`. The last line prints the path to the module
directory. Stop here if a command fails. Once verification succeeds, choose
**one** option and continue in the same SSH session.

- [2A. Set up file sharing](#set-up-file-sharing) – for a T95 without an existing Samba setup.
- [2B. Update an existing setup](#update-an-existing-setup) – to keep the current Samba configuration.

<a id="-set-up-file-sharing"></a>
<a id="set-up-file-sharing"></a>
<a id="quick-start-reproducible-restore"></a>

## 2A. Set up file sharing

Start with [step 1](#prepare-the-repository) and stay in the verified `server/samba-usb` directory.

> [!WARNING]
> **Fresh setup replaces Samba configuration after a private backup.**
> For an existing setup, [start with step 1](#prepare-the-repository), then
> choose **2B. Update an existing setup**.

**On the T95, same terminal, normal SSH user:**

```bash
export T95_USER="$(id -un)"
id "$T95_USER" &&
sha256sum --quiet -c MANIFEST.sha256 &&
sudo T95_USER="$T95_USER" DATA_PATH=/srv/t95-sd-data/Share ./scripts/restore-samba-usb-setup.sh
```

`sudo` requests your Linux password. If no Samba account exists, setup then
requests a separate Samba password. Password input stays invisible.
**Success: `Fertig.`** Then [verify access](#verify-after-installation).

If setup reports that the user manager does not yet know `sambashare`, it reports
failure and restores project configuration. Reboot the box in a controlled
manner. Return to the module directory printed in step 1 and repeat the setup
command. With linger enabled, a new SSH login alone does not refresh that
manager's groups.

<a id="update-an-existing-setup"></a>
<a id="-update-an-existing-setup"></a>

## 2B. Update an existing setup

[Clone and verify the repository in step 1](#prepare-the-repository) before
each update. Run the following command from the new `server/samba-usb`
directory in the same SSH session.

**On the T95, normal SSH user:**

```bash
sha256sum --quiet -c MANIFEST.sha256 &&
sudo T95_USER="$(id -un)" ./scripts/restore-samba-usb-setup.sh --update
```

Expected: `Fertig. Bestehende Samba-Konfiguration erhalten.` Samba passwords,
data path and custom Samba shares are preserved. Missing required Samba settings
are reported with correction guidance; update mode does not rewrite them.
udiskie restarts to load its configuration, then existing mounts are reconciled
with shares.

[Then verify status and file access](#verify-after-installation).

<a id="verify-after-installation"></a>

## ✅ Verify after installation

**On the T95, normal SSH user:**

```bash
sudo usb-eject --status
net usershare list
```

Expected: active automounter and a separate share for each supported mounted
USB filesystem. The usershare list may be empty without USB storage.
Fixed `T95-DATA` is not included in that list.

The drive overview shows connected USB drives; internal SD, eMMC and ZRAM
devices are hidden. Operations from earlier device connections are hidden too.
Warnings about a currently connected USB drive remain visible, including
mount failures or blocked ejections. Status alone does not establish that it
is safe to unplug; use the [eject command](#safely-eject-usb-storage).

<a id="client-and-vlc-access"></a>

## 📂 Client and VLC access

| Client | Address or action |
| --- | --- |
| Linux file manager | `smb://SERVER-IP/` |
| Windows Explorer | `\\SERVER-IP\` |
| Phone / VLC | SMB network access → server address → select share |

Replace `SERVER-IP` with the box address. Use your T95 username and **Samba
password**. Write and reopen a small file in `T95-DATA` or the chosen USB share.
Setup does not automatically change a read-only filesystem or existing ext4 permissions.

<a id="safely-eject-usb-storage"></a>

## ⏏️ Safely eject USB storage

Save open files and stop using the selected drive. Ejection affects all its partitions.
The automounter stays active for other drives. The [multi-drive hardware test](docs/RESTORE-CHECKLIST.en.md) is pending.

**On the T95, normal SSH user:**

```bash
net usershare list
read -r -p 'Share name of the drive to eject: ' T95_SHARE
```

Enter its actual name from the list and press Enter. Then:

**On the T95, same terminal, normal SSH user:**

```bash
sudo usb-eject "$T95_SHARE"
```

**This ejects the entire physical drive, including its other partitions and
shares.** Other physical drives remain usable.

**Which message do you see?**

- `USB-Datenträger kann entfernt werden.`<br>Power-off confirmed by device removal; unplug.
- `Sicher ausgehängt; Hardware bleibt eingeschaltet. Du kannst das Laufwerk abziehen.`<br>Mounts/shares removed; a per-drive remount guard is active. Safe to unplug.
- `FEHLER: Auswurf unvollständig…`<br>Do not unplug. Check status, close open files/terminal working directories and retry.

An error may leave some partitions already unmounted. The guard still applies
only to this drive. Repeating the command can resume an interrupted operation.
After successful unmounting, the drive remains guarded until unplugged.
Reconnecting creates a share again; rebooting also clears runtime guards.

<a id="undo-setup"></a>
<a id="restore-configuration-and-keep-secrets-private"></a>

## ↩️ Backup and recovery

Before changes, private backups are created at
`/var/lib/t95-samba/installation-…/`, including file copies and `state.json`.
Activation failures restore backed-up project files and earlier service states.
A failed rollback is recorded as `rollback-failed`. Packages, groups and shared
linger may remain.

A later deliberate return to an older setup is a manual administrative step:
inspect the selected backup and current changes first. There is no blanket
uninstall/restore command. Backups can contain private configuration and stay
on the box.

<a id="what-does-the-samba-module-set-up"></a>
<a id="result-at-a-glance"></a>

## ⚙️ Components and boundaries

| Component | Purpose |
| --- | --- |
| Samba | Fixed data share and authenticated dynamic USB usershares |
| UDisks + udiskie | Mount supported devices using an explicit project configuration |
| Shared Python core | Device identity, name locks, atomic JSON mappings and eject |
| udev eject guard | Hold back only the selected drive's current attachment |

`T95_USER`, `DATA_PATH` and `NETBIOS_NAME` customize fresh setup.
Without `DATA_PATH`, the default is `/srv/T95-DATA/Share`; without an eMMC mount
there, that folder also resides on SD. The recommended command therefore sets
an explicit SD path. `--update` preserves the existing Samba data path.
There is no automatic filesystem repair, formatting, force-mounting or recursive
change of existing ownership/permissions.

[Technical reference](docs/SAMBA-USB-SETUP.en.md) · [Troubleshooting](docs/TROUBLESHOOTING.en.md) ·
[Acceptance checklist](docs/RESTORE-CHECKLIST.en.md) · [Audit and limits](../../docs/SAMBA_USB_AUDIT.en.md)

[Changelog](CHANGELOG.en.md) · [Publishing notes](docs/GITHUB-PUBLISH.en.md) · [Back to optional services](../../docs/INSTALLATION.en.md#after-installation)

<!-- Compatibility anchors for older documentation links. -->
<a id="-further-documentation"></a>
<a id="-restore-configuration-and-keep-secrets-private"></a>
<a id="-result-at-a-glance"></a>
<a id="-undo-setup"></a>
<a id="-what-does-the-samba-module-set-up"></a>
<a id="2-check-your-linux-user-and-network"></a>
<a id="3-run-installation"></a>
<a id="change-settings-later"></a>
<a id="customize-setup"></a>
<a id="further-documentation"></a>
<a id="t95-samba--usb-automount"></a>
<a id="what-each-script-does"></a>
<a id="which-storage-location-should-i-use"></a>
