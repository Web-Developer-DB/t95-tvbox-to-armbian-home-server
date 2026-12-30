<a id="install-the-home-server"></a>

# 🚀 Install the home server

[Deutsch](INSTALLATION.md) | **English**

**After five steps, Armbian boots from microSD and you can manage your T95 over SSH.**
For a file server, add Samba afterwards and check access with a test file.

1. [Check the board and PC](#1-prepare-the-hardware-and-pc) · Box and Linux PC
2. [Prepare your microSD](#2-create-your-personal-sd-card) · Linux PC
3. [Boot and find the IP](#3-boot-the-box-and-find-its-network-address) · Home network
4. [Sign in and create a user](#4-first-ssh-login-and-normal-user) · PC → T95
5. [Protect the kernel and DTB before updates](#5-protect-the-kernel-and-dtb-before-updates) · T95

[Optional next steps](#after-installation) · [Help](TROUBLESHOOTING.en.md) · [Home](../README.en.md)

<a id="how-to-use-the-commands"></a>

<details>
<summary>New to the terminal? How to use the commands</summary>

## ⌨️ How to use the commands

Open **Terminal** from the Linux PC's application menu. Paste a command and press **Enter** to run it. You do not need to memorize it.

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

</details>

<a id="1-prepare-the-hardware-and-pc"></a>

## 🔎 1. Prepare the hardware and PC

**Disconnect power before opening the box. Compare the marking with the [board photos](../README.en.md#hardware-photos).**
Only `H616-T95MAX-AXP313A-V3.0` with 2 or 4 GB of RAM has been tested. The case name alone is insufficient.
For a different or unknown board, **stop here** and [identify the hardware](HARDWARE_IDENTIFICATION.en.md).
For other boards see the [porting guide](PORTING.en.md).

- **Box** – Have the correct power supply and an Ethernet cable to the router ready. Use SSH for access. Wi-Fi and HDMI are unverified for this setup.
- **microSD** – Choose a card you can erase. It must exceed the raw image size of 1,535,115,264 bytes and leave room for packages and data. The 128 GB reference size is not a minimum.
- **USB card reader** – The whole card must appear as `/dev/sdX` with `TRAN=usb`, `RM=1` and `TYPE=disk`. The writer does not support internal `/dev/mmcblk*` readers.
- **Linux PC** – Internet access, Bash and **at least 6 GB free** for the download, raw image, private copy and temporary files. Check that about 1.6 GB is available in `/tmp`. The package commands are for Ubuntu and Debian.

<details>
<summary>Windows – what must work in WSL2?</summary>

### Windows and WSL2

Native Linux is recommended. Windows requires an Ubuntu/Debian WSL2 shell
and reliable USB card-reader passthrough. `lsblk` must show `/dev/sdX`,
`TRAN=usb`, `RM=1`, and `TYPE=disk`; a Windows drive letter is insufficient.
Do not paste Bash blocks into PowerShell. If this mapping is unavailable,
perform SD preparation on native Linux. After writing SD, Windows can be an
SSH client. UART/FEL require their own serial/USB access; see
[UART setup](UART_BRINGUP.en.md). The PC scripts are not documented for macOS.

</details>

**On the Linux PC, regular user with `sudo`**

```bash
sudo apt update
sudo apt install -y bash git curl xz-utils coreutils util-linux e2fsprogs openssl parted udev sudo gawk openssh-client
df -h "$HOME" /tmp
```

`e2fsprogs` supplies `debugfs`/`e2fsck`; `parted` supplies `partprobe`.
Check the tools:

**On the Linux PC, regular user with `sudo`**

```bash
for tool in bash git curl xz sha256sum lsblk dd debugfs e2fsck openssl partprobe udevadm sudo awk ssh scp; do
  command -v "$tool" || { printf "Missing: %s\n" "$tool"; break; }
done
```

**Expected:** every command resolves to a path and home/temp storage has
enough free space. For missing commands, [see help](TROUBLESHOOTING.en.md#missing-tool).

<a id="ubuntu-tools"></a>

<details>
<summary>Optional on Ubuntu – install tools for automatic discovery</summary>

To use automatic IP discovery on native Ubuntu, install its tools now:

```bash
sudo apt install -y iproute2 nmap
```

</details>

**Check the reader.** Insert the card and run this read-only command on the Linux PC.

```bash
lsblk -b -o NAME,SIZE,MODEL,SERIAL,TRAN,RM,TYPE,MOUNTPOINTS
```

**Continue to [step 2](#2-create-your-personal-sd-card)** when the size, model, serial number and USB properties match.
If unsure, [check the reader](TROUBLESHOOTING.en.md#sd-card-not-detected).

<a id="2-create-your-personal-sd-card"></a>

## 💾 2. Create your personal SD card

First [check your board, PC and card reader](#1-prepare-the-hardware-and-pc).
Choose **one** method – the English installer below (recommended), the [offline option](#offline) or [manual preparation](#manual-alternative-for-sd-preparation).

> [!CAUTION]
> The selected USB medium is overwritten completely. Disconnect other USB
> storage where practical. Check size, model, and serial before confirming
> the exact device path.

<a id="4gb-preview"></a>

### v1.0.2 · One installer for 2 GB and 4 GB RAM

Use the same image for both variants of `H616-T95MAX-AXP313A-V3.0`.
U-Boot detects the available RAM. Keep your working card as a backup.
The generic image has a locked root account. Use the installer to create
a private copy before writing the card.

**On the Linux PC, open Bash as a regular user.** This command checks the
installer's SHA-256 digest before running it.

```bash
t95=$(curl -fsSL 'https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/releases/download/v1.0.2/install-t95-v1.0.2.sh') && sha256sum -c <(echo 'f4ca72c4c507045278a1b32a90672f38f1df20c17b2e922413f1a81bc45a8367  -') <<< "$t95" && bash -c "$t95"
```

<a id="installer-prompts"></a>

**In the installer on the Linux PC**

1. The installer verifies the download and the extracted image. Enter your
   initial root password twice. The terminal hides your input.
2. At `Write the microSD now? [y/N]` press **Y** to list removable USB disks.
   **Enter** prepares the file only. A second run can reuse the verified
   private copy and its password.
3. Check size, model and serial number. Type the exact whole-disk path to
   erase the selected card. Press **Enter** without a path to cancel.
4. Use your Linux PC password if `sudo` asks. Wait for
   `SD card written, read back and verified.` before removing the card.

Keep `~/t95-install/v1.0.2/t95-private/` private. Older copies without manual regional setup are preserved.
If you see `Preparation complete. No card written.`, **the card is still unwritten**. [Return to the write prompt](TROUBLESHOOTING.en.md#no-card-written).

**Only continue to [step 3](#3-boot-the-box-and-find-its-network-address) after `SD card written, read back and verified.`**
For errors, [look up the installer message](TROUBLESHOOTING.en.md#installer-messages).

<a id="offline"></a>

<details>
<summary>Offline option – run the installer from a local folder</summary>

**Offline installation.** Download `install-t95-v1.0.2.sh` and the `.img.xz`
from [v1.0.2](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/releases/tag/v1.0.2) into an empty folder.
Open Bash there. The installer includes all three helpers and verifies
the image before use. The PC must already have the tools from step 1.
**The installer overwrites the entire selected USB drive.** Check its size, model and serial number first.

```bash
echo 'f4ca72c4c507045278a1b32a90672f38f1df20c17b2e922413f1a81bc45a8367  install-t95-v1.0.2.sh' | sha256sum -c - &&
  bash install-t95-v1.0.2.sh --local .
```

Continue with the [password and card prompts](#installer-prompts).

</details>

<a id="manual-alternative-for-sd-preparation"></a>

<details>
<summary>Manual alternative – replaces step 2 only</summary>

## 🛠️ Manual alternative for SD preparation

**Linux PC · normal user with `sudo` for writing.** This replaces **step 2
only**, for a new preparation. Do not repeat it after a successful installer
run. Step 1 hardware and PC requirements still apply.

### A. Download and verify the release

**On the Linux PC, normal user; `sudo` where shown:**

```bash
mkdir -p "$HOME/t95-install"
cd "$HOME/t95-install"
git clone --branch v1.0.2 --depth 1 \
  https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server.git t95-release-tools
curl -fL --retry 3 -O https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/releases/download/v1.0.2/T95-H616-AXP313A-Armbian-26.8.4-6.18.48-v1.0.2.img.xz
curl -fL --retry 3 -O https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/releases/download/v1.0.2/SHA256SUMS
grep -F '  T95-H616-AXP313A-Armbian-26.8.4-6.18.48-v1.0.2.img.xz' SHA256SUMS | sha256sum -c -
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
xz -dk --keep T95-H616-AXP313A-Armbian-26.8.4-6.18.48-v1.0.2.img.xz
mkdir -p t95-private
bash t95-release-tools/tools/provision-t95-release-image.sh \
  T95-H616-AXP313A-Armbian-26.8.4-6.18.48-v1.0.2.img \
  t95-private/t95-personal.img PROVISION-T95-ROOT-PASSWORD
```

After you enter your password twice, the installer displays
`Private image created and verified.` The fixed confirmation
token `PROVISION-T95-ROOT-PASSWORD` stays unchanged. For existing files, choose
new names or reuse them through the recommended installer; this manual path
does not overwrite a personal image.

### C. Select the card and write with verification

**The selected USB drive will be overwritten.** Recheck the target. Stop if unsure.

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

**Expected:** `SD card written, read back and verified.`
Keep `WRITE-T95-PROVISIONED-TO-SDX` unchanged; the prompted device path
identifies your card. Continue with [step 3](#3-boot-the-box-and-find-its-network-address).
This PC writing path does not access eMMC.

</details>

<a id="3-boot-the-box-and-find-its-network-address"></a>

## 🌐 3. Boot the box and find its network address

With the T95 powered off, insert the verified card and connect Ethernet to the router.
The PC must be on the same home network. Choose **one** way to find the **T95’s IPv4 address**.

- **Already know its IP?** Turn on the box and [sign in](#4-first-ssh-login-and-normal-user).
- **Ubuntu** – [Find the T95 automatically](#ubuntu-find-the-t95-directly).
- **Any system** – [Find the T95 in the router’s device list](#t95-in-the-router-device-list). On Windows you can [open the router with PowerShell](#windows-open-the-router).

<a id="ubuntu-alternative-find-the-t95-on-your-home-network"></a>
<a id="ubuntu-find-the-t95-directly"></a>

<details>
<summary>Ubuntu – find the T95 on your home network</summary>

### Ubuntu: find the T95 directly

Install the [discovery tools from step 1](#ubuntu-tools) first.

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

<details>
<summary>Ubuntu – run the finder locally</summary>

**Run the script manually:** Open [`find-t95.sh` on GitHub](../tools/find-t95.sh).
Copy the source into a file named `find-t95.sh` or download it using **Raw**.
Open a terminal in the folder where you saved it:

```bash
bash ./find-t95.sh --english
```

</details>

</details>

<a id="windows-open-the-router"></a>

<details>
<summary>Windows – open the router with PowerShell</summary>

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

</details>

<a id="t95-in-the-router-device-list"></a>

### Find the T95 in the router device list

The **router IP** opens the router settings. For SSH and Samba use the **T95’s IP** from the device list.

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

After account creation, choose your **time zone manually**. Enter the numbers
for your continent, country and region as prompted. Confirm the displayed
time zone, then choose your **language and region** (for example `en_GB.UTF-8`).
Select `Other languages and regions` for the full list. Setup uses Ethernet
and skips both the location lookup and the old optional Wi-Fi prompt.

Leave the box powered on while it generates the language files. If a
setting fails, finish signing in and run `sudo dpkg-reconfigure tzdata`
for the time zone or `sudo dpkg-reconfigure locales` for the language.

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

<details>
<summary>How much RAM did Armbian detect?</summary>

**Check the RAM after login** with `free -h` and `grep '^MemTotal:' /proc/meminfo`.
The tested boxes reported about 1.9 GiB and 3.8 GiB respectively.
[Hardware test results](VALIDATION.en.md#ram-v102).

</details>

<a id="5-protect-the-kernel-and-dtb-before-updates"></a>

## 🔒 5. Protect the kernel and DTB before updates

> [!CAUTION]
> **Apply both holds before installing software or updates.**
> Wait before running `apt upgrade`, `apt full-upgrade` or `armbian-upgrade`.
> An incompatible kernel or hardware description can prevent boot or disable Ethernet.

**On the T95 over SSH as your regular user**

```bash
sudo apt-mark hold linux-image-current-sunxi64 linux-dtb-current-sunxi64
apt-mark showhold
uname -r
```

**Check the result.** `apt-mark showhold` must list both `linux-image-current-sunxi64` and `linux-dtb-current-sunxi64`.
`uname -r` must report `6.18.48-current-sunxi64`. If anything differs, [stop and check the kernel](TROUBLESHOOTING.en.md#kernel-version-mismatch).

<details>
<summary>Why keep both packages on hold?</summary>

The kernel controls the hardware. The DTB describes how the components on your board are connected.
These versions were tested together. A deliberate change requires a backup and fresh hardware checks.
See the [release guide](RELEASE.en.md#protect-kernel-and-dtb).

</details>

> [!TIP]
> **Both holds and the version match? Your base system is ready.**
> You can now use the T95 over SSH. Keep both packages on hold during normal use.
> You can now update other Debian and Armbian packages.

<a id="after-installation"></a>
<a id="8-daily-use-and-optional-extensions"></a>
<a id="-8-daily-use-and-optional-extensions"></a>

## Choose what to do next

You can stop here. Each of these tasks is optional and independent.

- [Sign in again, reboot or shut down](DAILY_USE.en.md)
- [Back up the base system](#6-back-up-the-base-system)
- [Set up Samba and open a test file](#7-set-up-file-sharing)
- [Install the SSH dashboard](SSH_DASHBOARD.en.md) · [Install the Bluetooth player](../server/bluetooth/README.en.md) · [Set up both together](../server/setup/README.en.md)
- [Understand eMMC data storage](TECHNICAL_REFERENCE.en.md#emmc-as-an-internal-data-drive) – using it requires a separate backup, partitioning and mounting.

<a id="6-back-up-the-base-system"></a>

<a id="6-back-up-the-base-system-optional"></a>

<a id="️-6-back-up-the-base-system-optional"></a>

### Optional · Back up the base system

An [SD backup](BACKUP.en.md) preserves accounts, settings, services and files on the SD.
Allow space for the entire card on another drive, up to 128 GB for a 128 GB card.
You can also back up later or reinstall Armbian if needed. Back up files on USB and eMMC separately.
**Skipping the backup?** Leave the T95 on to continue setting up services.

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
<a id="-7-set-up-file-sharing"></a>

### Optional · Set up file sharing

**T95 over SSH** – Open [Samba and USB](../server/samba-usb/README.en.md).
Check the requirements and choose a new setup or an update.
The recommended new setup puts `T95-DATA` on the **system SD** using `DATA_PATH=/srv/t95-sd-data/Share`.
USB drives have separate shares. The eMMC stays unchanged.

**After `Fertig.` on the client PC** – Replace `<T95-IP>` with the T95’s IPv4 address.
Open the path in your file manager.

- Linux – `smb://<T95-IP>/T95-DATA`
- Windows Explorer – `\\<T95-IP>\T95-DATA`

Sign in with your T95 username and **Samba password**.
Write a test file and open it again. For problems, [check shares and authentication](TROUBLESHOOTING.en.md#share-missing-or-access-denied).
[Eject USB drives safely](../server/samba-usb/README.en.md#safely-eject-usb-storage) before unplugging them, then reinsert and check access.

[Back to choices](#after-installation) · [Dashboard and Bluetooth tests](VALIDATION.en.md#dashboard-and-bluetooth) · [Full guide acceptance still pending](VALIDATION.en.md#installation-guide-acceptance)
