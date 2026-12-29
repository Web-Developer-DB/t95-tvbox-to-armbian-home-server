# T95 Max · 4 GB RAM · Preview 1

> **Archived preview.** For new installations on either RAM variant, use the
> [v1.0.2 installer](../docs/INSTALLATION.en.md#2-create-your-personal-sd-card).
> The steps below use the updated tools to reproduce the preview test.

This is a full microSD image for a fresh installation on the **4 GB RAM**
variant of the T95 Max (`H616-T95MAX-AXP313A-V3.0`). U-Boot now checks for
up to 4 GiB of RAM. The signed first-stage loader, Armbian 26.8.4 and Linux
6.18.48 are unchanged from v1.0.1.

**Experimental.** Use a spare microSD and keep your working card. For **2 GB RAM** boxes, use
[stable v1.0.2](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/releases/tag/v1.0.2).

## One-command installation

Check the [PC and card reader requirements](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/blob/main/docs/INSTALLATION.en.md#1-prepare-the-hardware-and-pc).
Run the following command as a regular user on your Linux PC.

```bash
t95_preview=$(curl -fsSL 'https://raw.githubusercontent.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/v1.0.2/tools/install-t95-4gib-preview.sh') && bash -c "$t95_preview"
```

The installer downloads and verifies the 4 GB preview. Enter your new root
password twice. Input is hidden. The copy under `~/t95-4gb-preview/`
is private. **The selected USB drive will be erased.** Answer **Y** to
write, check the size, model and serial number, then type the exact device
path of your spare card. Press Enter without a path to cancel.

After verification, insert the card while the box is powered off and
follow the [boot and SSH instructions](https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server/blob/main/docs/INSTALLATION.en.md#3-boot-the-box-and-find-its-network-address).

The installer uses English throughout. After creating your account on the
box, select the country and time zone manually, then choose the language
and region. No IP location lookup is needed. Leave the box powered on
while it generates the language files.

<details>
<summary>Alternative manual installation</summary>

Download the `.img.xz` file and `SHA256SUMS` from this release into a new
directory. Open a terminal there and verify the download.

```bash
image=T95-H616-AXP313A-Armbian-26.8.4-6.18.48-v1.0.2-4gib-preview.1.img
grep -F "  $image.xz" SHA256SUMS | sha256sum -c -
```

Continue only if the preview image reports `OK`. The generic image has a
locked root account. Use the v1.0.2 tools to set your password locally in
a private copy. Keep the copy and its manifest private.

```bash
git clone --branch v1.0.2 --depth 1 \
  https://github.com/Web-Developer-DB/t95-tvbox-to-armbian-home-server.git t95-release-tools
xz -dk "$image.xz"
mkdir -m 700 t95-private
bash t95-release-tools/tools/provision-t95-release-image.sh \
  "$image" t95-private/t95-personal.img PROVISION-T95-ROOT-PASSWORD
```

After successful personalization, identify the spare microSD in your USB
reader. **The writer erases the entire selected card.** Check the size and
model and use the whole disk with `TRAN=usb`, `RM=1` and `TYPE=disk`.

```bash
lsblk -b -o NAME,SIZE,MODEL,SERIAL,TRAN,RM,TYPE,MOUNTPOINTS
```

```bash
read -r -p 'Verified spare microSD device (whole disk): ' T95_SD
```

```bash
bash t95-release-tools/tools/write-t95-provisioned-image-to-sd.sh \
  "$T95_SD" t95-private/t95-personal.img \
  t95-private/t95-personal.img.t95-provisioned-manifest \
  WRITE-T95-PROVISIONED-TO-SDX
```

</details>

## What to report

I only have the 2 GB variant for testing. Your results from a 4 GB box
will help confirm whether the additional memory is accessible.
After a cold boot from the preview card, please share the output of these
read-only commands from the box. SSH is enough.

```sh
grep '^MemTotal:' /proc/meminfo
for reg in /sys/firmware/devicetree/base/memory*/reg; do
  [ -r "$reg" ] || continue
  od -An -v -tx1 "$reg"
done
```

If the preview fails to boot, unplug the box, switch back to your working
card and let me know whether the preview was reachable over Ethernet.
