<a id="install-the-home-server"></a>

# 🚀 Install the home server

[Deutsch](INSTALLATION.md) | **English**

Follow this guide from a matching TV box to your first file transfer.
The steps explain terminal use and the connection to your box. Use the recommended installer; the
[manual alternative](#manual-alternative-for-sd-preparation) replaces only
step 2. Do not perform both paths in sequence.

| Phase | Where? | Goal |
| --- | --- | --- |
| 🔎 [1. Prepare](#1-prepare-the-hardware-and-pc) | Box + Linux PC | Check board, tools, and space |
| 💾 [2. Create SD](#2-create-your-personal-sd-card) | Linux PC | Own password and verified SD |
| 🌐 [3–4. Connect](#3-boot-the-box-and-find-its-network-address) | Box, router + PC | Find IP and create user |
| 🔒 [5. Protect kernel](#5-protect-the-kernel-and-dtb-before-updates) | T95 over SSH | Hold kernel and DTB before updates |
| 🗂️ [6. Optional backup](#6-back-up-the-base-system) | T95 → Linux PC | Preserve configured SD state |
| 📂 [7–8. Use it](#7-set-up-file-sharing) | T95 + client PC | File access and optional extensions |

[Home](../README.en.md) · [Troubleshooting by symptom](TROUBLESHOOTING.en.md)

> [!TIP]
> **New to the terminal?** Read “How to use the commands” first, then follow the numbered steps in order. Manual SD preparation is an alternative, not an extra step.

<a id="how-to-use-the-commands"></a>

## ⌨️ How to use the commands

Open **Terminal** from the Linux PC's application menu. A command is one line
you paste and run with **Enter**. You do not need to memorize it.

- **On the Linux PC** means your computer, including image preparation.
- **On the T95** means the SSH connection opened in step 4. SSH is remote
  access to the box; its commands run on the box even though the window is on the PC.
- **Normal user** means your personal account rather than `root`.
  `sudo` permits an administrative action and may ask for that user's password.
- Password entry shows no letters or stars. Type the password and press Enter.
- Run blocks in order. If a command asks a question, answer it before copying
  the next block. Text labelled **Expected** describes the response; do not type it.
- After an error, use the linked help before continuing. Keep related commands
  in the same window so selected addresses and paths remain available.

<a id="1-prepare-the-hardware-and-pc"></a>

## 🔎 1. Prepare the hardware and PC

**Location: powered-off box and Linux PC; no writing yet.**

- Compare the exact PCB marking **`H616-T95MAX-AXP313A-V3.0`** with the
  [hardware photos](../README.en.md#hardware-photos). “T95” on the case is not
  enough. Stop for a different or unknown board and use the
  [developer porting path](PORTING.en.md).
- Prepare an expendable microSD, a **USB card reader**, Ethernet to your
  router, and the box's correct, reliable power supply. The writer requires
  `/dev/sdX`, `TRAN=usb`, `RM=1`, and `TYPE=disk`. Internal readers appearing
  as `/dev/mmcblk*` are unsupported.
- The card must exceed the raw image size, **1,535,115,264 bytes**, with
  additional space for packages and data. The reference used 128 GB; that is
  not a minimum. Allow **at least 6 GB free** on the PC for the download, raw
  image, personal copy, and temporary filesystem; `/tmp` also needs about
  1.6 GB free.
- **Only for an optional SD backup:** reserve at least the entire SD card's
  size on another drive. A 128-GB card may require close to that amount of
  free backup space. The 6 GB above covers image preparation; this additional
  backup space is unnecessary if you skip the backup.
- This server path uses **Ethernet and SSH**. Wi-Fi and an HDMI display are
  not verified prerequisites.

**On the Linux PC, normal user; `sudo` where shown:**

```bash
sudo apt update
sudo apt install -y bash git curl xz-utils coreutils util-linux e2fsprogs openssl parted udev sudo gawk openssh-client
df -h "$HOME" /tmp
```

`e2fsprogs` supplies `debugfs`/`e2fsck`; `parted` supplies `partprobe`.
Check the tools:

**On the Linux PC, normal user; `sudo` where shown:**

```bash
for tool in bash git curl xz sha256sum lsblk dd debugfs e2fsck openssl partprobe udevadm sudo awk ssh scp; do
  command -v "$tool" || { printf "Missing: %s\n" "$tool"; break; }
done
```

**Expected:** every command resolves to a path and home/temp storage has
enough free space. For missing commands, [see help](TROUBLESHOOTING.en.md#missing-tool).

To use automatic IP discovery on native Ubuntu, install its tools now:

```bash
sudo apt install -y iproute2 nmap
```

### Windows and WSL2

Native Linux is recommended. Windows requires an Ubuntu/Debian WSL2 shell
and reliable USB card-reader passthrough. `lsblk` must show `/dev/sdX`,
`TRAN=usb`, `RM=1`, and `TYPE=disk`; a Windows drive letter is insufficient.
Do not paste Bash blocks into PowerShell. If this mapping is unavailable,
perform SD preparation on native Linux. After writing SD, Windows can be an
SSH client. UART/FEL require their own serial/USB access; see
[UART setup](UART_BRINGUP.en.md). The PC scripts are not documented for macOS.

<a id="2-create-your-personal-sd-card"></a>

## 💾 2. Create your personal SD card

> [!CAUTION]
> The selected USB medium is overwritten completely. Disconnect other USB
> storage where practical. Check size, model, and serial before confirming
> the exact device path.

Choose one installation path for your board.

<a id="4gb-preview"></a>

### 4 GB RAM · Preview 1

Hardware testing on `H616-T95MAX-AXP313A-V3.0` is pending. Keep your
working card and use a spare microSD. Once `v1.0.2-4gib-preview.1` is
published, run this command as a regular user on your Linux PC.

```bash
t95_preview=$(curl -fsSL 'https://raw.githubusercontent.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/v1.0.2-4gib-preview.1/tools/install-t95-4gib-preview.sh') && bash -c "$t95_preview"
```

The installer checks the download and the extracted image. Enter your root
password twice at the German password prompts. Answer **Y** to write, then
confirm the **exact device path** of your spare card. Press Enter without a
path to cancel. Keep the copy under `~/t95-4gb-preview/` private. You can
reuse it on the next run.

After successful write verification, go directly to
[step 3](#3-boot-the-box-and-find-its-network-address). After a cold boot,
run these commands on the box over SSH and share the output in the issue.
No administrator privileges are required.

```sh
grep '^MemTotal:' /proc/meminfo
for reg in /sys/firmware/devicetree/base/memory*/reg; do
  [ -r "$reg" ] || continue
  od -An -v -tx1 "$reg"
done
```

If the preview fails to boot, unplug the box and reinsert your working
card. Please mention whether the box was reachable over Ethernet.

### 2 GB RAM · Stable v1.0.1

**On the Linux PC, normal user; `sudo` where shown:**

```bash
mkdir -p "$HOME/t95-install"
cd "$HOME/t95-install"
export T95_WORKDIR="$PWD"
bash <(curl -fsSL https://raw.githubusercontent.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/main/tools/install-t95-release.sh)
```

The launcher is downloaded from `main`; it downloads base image **`v1.0.1`**
and explicitly obtains its image tools from **tag `v1.0.1`**. Optional server
modules are obtained separately from `main`; see [source versions](../README.en.md#source-versions).

The installer downloads/verifies the image, asks twice for your own **initial
root password** with hidden input, and creates a personal copy. Answer `Y` to
the SD-writing question, then enter the exact displayed device path. Without
confirmation, it only prepares the personal image file.

**Expected:** after writing, `ERFOLG: SD-Karte ist vorbereitet.` confirms that
the card was read back and checked. Remove it safely only afterward. On
failure, use [the matching troubleshooting entry](TROUBLESHOOTING.en.md).

On another run, reuse a matching personal copy or create a timestamped new
copy. Reusing a copy preserves its password; a new directory is unnecessary.

> [!IMPORTANT]
> The public image has **no default password** and password login is disabled
> before personalization. Do not flash the unchanged `.img.xz` with a generic
> flashing program. Keep personal `.img` and `.t95-provisioned-manifest` files private.

<a id="3-boot-the-box-and-find-its-network-address"></a>

## 🌐 3. Boot the box and find its network address

Insert the prepared SD card while the T95 is powered off. Connect its Ethernet
port to the router. The PC must be on the same home network. Choose one:

- [Ubuntu: find the T95 directly](#ubuntu-find-the-t95-directly)
- [Windows: open the router and find the T95 IP](#windows-open-the-router)
- [Router page already open? Go to the device list](#t95-in-the-router-device-list)

<a id="ubuntu-alternative-find-the-t95-on-your-home-network"></a>
<a id="ubuntu-find-the-t95-directly"></a>

### Ubuntu: find the T95 directly

On the **Ubuntu PC**, open a terminal with **Ctrl + Alt + T**. Copy the command
and press Enter. It downloads the script from GitHub and starts the search
after the download succeeds:

```bash
t95_finder=$(curl -fsSL 'https://raw.githubusercontent.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/main/tools/find-t95.sh') && bash -c "$t95_finder" -- --english
```

The script shows the detected home network and guides you through powering
on the T95 or briefly unplugging its Ethernet cable. Device discovery may
ask for your Ubuntu user password through `sudo`. If the result is
unambiguous, the script prints a likely T95 IP and a ready-to-copy SSH command.
Continue with [step 4](#4-first-ssh-login-and-normal-user).
If the search is inconclusive, open the [router device list](#t95-in-the-router-device-list).

**Run the script manually:** Open [`find-t95.sh` on GitHub](../tools/find-t95.sh).
Copy the source into a file named `find-t95.sh` or download it using **Raw**.
Open a terminal in the folder where you saved it:

```bash
bash ./find-t95.sh --english
```

<a id="windows-open-the-router"></a>

### Windows: open the router and find the T95 IP

Turn on the T95. Open **PowerShell** from the Windows Start menu.
Copy the entire block and press Enter. It displays the router's IP address
and opens its page in your browser. If it lists several routers, select the
number of the connection to your home network.

```powershell
& {
    $routers = @(Get-NetIPConfiguration | ForEach-Object {
        $connection = $_
        foreach ($gateway in $connection.IPv4DefaultGateway) {
            if ($gateway.NextHop -and $gateway.NextHop -ne '0.0.0.0') {
                [pscustomobject]@{ Connection = $connection.InterfaceAlias; Address = $gateway.NextHop }
            }
        }
    } | Sort-Object Address -Unique)

    if ($routers.Count -eq 0) {
        Write-Host 'No router found. Connect the PC to your home network and try again.'
        return
    }

    $choice = 1
    if ($routers.Count -gt 1) {
        for ($i = 0; $i -lt $routers.Count; $i++) {
            Write-Host ("{0}) {1} ({2})" -f ($i + 1), $routers[$i].Connection, $routers[$i].Address)
        }
        if (-not [int]::TryParse((Read-Host 'Number of the connection to your home router'), [ref]$choice) -or
            $choice -lt 1 -or $choice -gt $routers.Count) {
            Write-Host 'Invalid choice. Run the command again.'
            return
        }
    }

    $address = $routers[$choice - 1].Address
    Write-Host "Router IP: ${address}"
    Start-Process "http://$address"
}
```

Sign in to your router and follow the device-list instructions below.

<a id="t95-in-the-router-device-list"></a>

### Find the T95 in the router device list

1. Turn on the T95 if it is still off.
2. Open **Connected devices** or **Home Network → Network** in your router.
   On a FRITZ!Box, the list is under **Network Connections**.
3. Note the T95's **IPv4 address**. If the device name is unclear, compare
   the list before and after unplugging and reconnecting **only the T95's
   Ethernet cable**. Look for the device that shows as connected again.
   Keep the power supply connected.

Continue with [step 4](#4-first-ssh-login-and-normal-user).
If the box never gets an address, [check networking and boot](TROUBLESHOOTING.en.md#no-ip-address).

<a id="4-first-ssh-login-and-normal-user"></a>

## 🔑 4. First SSH login and normal user

If the Ubuntu finder printed the SSH command, you can run it directly.
Otherwise copy the block for your system and enter the T95 IPv4 address
from step 3.

**Ubuntu or another Linux shell:**

```bash
read -r -p 'T95 IP address: ' T95_IP
ssh "root@$T95_IP"
```

**Windows PowerShell:**

```powershell
$T95_IP = Read-Host 'T95 IP address'
ssh "root@$T95_IP"
```

SSH shows a new host-key fingerprint on first contact. This identifies the
box's key; it is not your password. Identify the device as described in step 3. An
independent comparison is possible from a trusted local UART console using
`ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`. Accept the key only after
identifying the box. For a changed-key warning after an earlier login,
[see help](TROUBLESHOOTING.en.md#ssh-login-fails).

Use the root password chosen during step 2. Password entry shows no
characters. Finish Armbian's first-run dialog, including password changes
and creation of a normal user; retain that username privately.

**Expected:** a normal user with `sudo` exists. Exit the root session with
`exit` if necessary. If the dialog already ended the session, reconnect
directly. Run the next block on the PC:

**Ubuntu or another Linux shell:**

```bash
read -r -p 'T95 IP address: ' T95_IP
read -r -p 'Normal Linux user on the T95: ' T95_LOGIN
ssh "$T95_LOGIN@$T95_IP"
```

**Windows PowerShell:**

```powershell
$T95_IP = Read-Host 'T95 IP address'
$T95_LOGIN = Read-Host 'Normal Linux user on the T95'
ssh "$T95_LOGIN@$T95_IP"
```

**On the T95, normal SSH user; `sudo` where shown:**

```bash
whoami
sudo -v
```

`whoami` must show your normal username, not `root`. `sudo` requests that
user's Linux password. For problems, [check access](TROUBLESHOOTING.en.md#ssh-login-fails).

| Access | Password |
| --- | --- |
| Initial root login | Image-personalization password; a first-run password change supersedes it |
| SSH as normal user | That user's Linux password |
| `sudo` as normal user | The same Linux password |
| Samba file shares | Separate Samba password, set during Samba setup |

<a id="5-protect-the-kernel-and-dtb-before-updates"></a>

## 🔒 5. Protect the kernel and DTB before updates

> [!CAUTION]
> Do not run `apt upgrade`, `apt full-upgrade`, or `armbian-upgrade` first.
> The kernel and DTB hardware description must match the tested board.
> Replacing them can break booting or Ethernet.

**On the T95, normal SSH user; `sudo` where shown:**

```bash
sudo apt-mark hold linux-image-current-sunxi64 linux-dtb-current-sunxi64
apt-mark showhold
uname -r
```

**Expected:** both package names appear and the kernel is
`6.18.48-current-sunxi64`. On a mismatch, [stop and check](TROUBLESHOOTING.en.md#kernel-version-mismatch).
Normal Debian/Armbian packages may then be updated. Deliberate kernel/DTB
updates require a backup and renewed hardware checks; see the
[release handbook](RELEASE.en.md).

<a id="6-back-up-the-base-system"></a>

<a id="6-back-up-the-base-system-optional"></a>

## 🗂️ 6. Back up the base system (optional)

**This step is optional.** You can reinstall the base system on SD at any
time using this installation guide, then set up accounts and services again.
A full SD backup preserves your configured state, including accounts,
settings, and files on the SD at the time of backup. Personal files can also
be backed up separately.

**Skip the backup:** leave the box running and continue directly with
[step 7](#7-set-up-file-sharing). Do not run the shutdown command below.

<details>
<summary>Optional: create a base-system backup now</summary>

**On the T95, normal SSH user; `sudo` where shown:**

```bash
sudo poweroff
```

After full shutdown, remove the card and create/verify a
[complete SD backup](BACKUP.en.md) on the Linux PC. This captures the working
base system before adding services and contains private credentials.

**Expected:** the backup and checksum are saved on another drive. Reinsert
the SD while the box is off, connect Ethernet, boot, and reconnect as the
normal SSH user from step 4.

</details>

<a id="7-set-up-file-sharing"></a>

## 📂 7. Set up file sharing

**T95 · normal SSH user with `sudo`:** follow the
[File server setup](../server/samba-usb/README.en.md#quick-start-reproducible-restore).
It is the authoritative installation and client-test guide; commands are not
duplicated here.

The recommended invocation explicitly sets `DATA_PATH=/srv/t95-sd-data/Share`:
the fixed **`T95-DATA` share is on the system SD**. USB storage appears as
additional independent shares. The script does not partition or format eMMC.

**Expected:** the script prints `Fertig.`. On your PC, open
`smb://<T95-IP>/T95-DATA` in a file manager, authenticate with your normal
username and Samba password, and write/read a small test file. The address is
a file-manager location, not a terminal command. For problems,
[check shares and authentication](TROUBLESHOOTING.en.md#share-missing-or-access-denied).

<a id="8-daily-use-and-optional-extensions"></a>

## 🧭 8. Daily use and optional extensions

Use [everyday use](DAILY_USE.en.md) to reconnect, reboot, or shut down.

- [Eject USB safely](../server/samba-usb/README.en.md#safely-eject-usb-storage)
  before unplugging; reinsert and test access afterward.
- Optionally make an [SD backup](BACKUP.en.md) of the configured system.
  It excludes USB/eMMC data; back up personal data there separately and regularly.
- Add the [dashboard](SSH_DASHBOARD.en.md) and
  [Bluetooth player](../server/bluetooth/README.en.md) after the base system.
  The project maintainer tested the documented steps on 2026-10-17 and
  confirmed they work.
- [eMMC data storage](TECHNICAL_REFERENCE.en.md#emmc-as-an-internal-data-drive)
  is a later extension requiring its own backup, partitioning, and mounting.

A complete run of this newly organized guide on a separate SD is still open.
Use the [acceptance checklist](VALIDATION.en.md#installation-guide-acceptance).

<a id="manual-alternative-for-sd-preparation"></a>

## 🛠️ Manual alternative for SD preparation

**Linux PC · normal user with `sudo` for writing.** This replaces **step 2
only**, for a new preparation. Do not repeat it after a successful installer
run. Step 1 hardware and PC requirements still apply.

### A. Download and verify the release

**On the Linux PC, normal user; `sudo` where shown:**

```bash
mkdir -p "$HOME/t95-install"
cd "$HOME/t95-install"
git clone --branch v1.0.1 --depth 1 \
  https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server.git t95-release-tools
curl -fL --retry 3 -O https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/releases/download/v1.0.1/T95-H616-AXP313A-Armbian-26.8.4-6.18.48-v1.0.1.img.xz
curl -fL --retry 3 -O https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/releases/download/v1.0.1/SHA256SUMS
grep -F '  T95-H616-AXP313A-Armbian-26.8.4-6.18.48-v1.0.1.img.xz' SHA256SUMS | sha256sum -c -
```

**Expected:** image verification prints `OK`. The checksum list also contains
developer files; this path checks only the downloaded image. If
`t95-release-tools` already exists, use the recommended installer or a new
working directory rather than overwriting it.

### B. Create a personal copy

In the same PC terminal:

**On the Linux PC, normal user; `sudo` where shown:**

```bash
cd "$HOME/t95-install"
xz -dk --keep T95-H616-AXP313A-Armbian-26.8.4-6.18.48-v1.0.1.img.xz
mkdir -p t95-private
bash t95-release-tools/tools/provision-t95-release-image.sh \
  T95-H616-AXP313A-Armbian-26.8.4-6.18.48-v1.0.1.img \
  t95-private/t95-personal.img PROVISION-T95-ROOT-PASSWORD
```

**Expected:** after entering your password twice,
`ERFOLG: persönliche lokale Image-Kopie erzeugt.`. The fixed confirmation
token `PROVISION-T95-ROOT-PASSWORD` stays unchanged. For existing files, choose
new names or reuse them through the recommended installer; this manual path
does not overwrite a personal image.

### C. Select the card and write with verification

**On the Linux PC, normal user; `sudo` where shown:**

```bash
lsblk -b -o NAME,SIZE,MODEL,SERIAL,TRAN,RM,TYPE,MOUNTPOINTS
```

Check the whole card using the criteria from step 1. Then enter this prompt:

**On the Linux PC, normal user; `sudo` where shown:**

```bash
read -r -p 'Verified SD device, e.g. /dev/sdb: ' T95_SD
```

Answer with your checked device path, press Enter, then run the writer:

**On the Linux PC, normal user; `sudo` where shown:**

```bash
bash "$HOME/t95-install/t95-release-tools/tools/write-t95-provisioned-image-to-sd.sh" \
  "$T95_SD" \
  "$HOME/t95-install/t95-private/t95-personal.img" \
  "$HOME/t95-install/t95-private/t95-personal.img.t95-provisioned-manifest" \
  WRITE-T95-PROVISIONED-TO-SDX
```

**Expected:** `ERFOLG: Personalisierte SD wurde vollständig zurückgelesen und geprüft.`
Keep `WRITE-T95-PROVISIONED-TO-SDX` unchanged; the prompted device path
identifies your card. Continue with [step 3](#3-boot-the-box-and-find-its-network-address).
This PC writing path does not access eMMC.
