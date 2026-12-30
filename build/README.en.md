<a id="host-side-build-chain"></a>

# 🛠️ Host-side build chain

[Deutsch](README.md) | **English**

These files document the laboratory process and host-side construction of the
working T95 image. No script under `build/` should open an SD card, FEL device,
or internal eMMC. SD write operations live exclusively under `tools/` and
require a confirmation token.

The current hardware-validated boot path is described in
[../docs/RELEASE.en.md](../docs/RELEASE.en.md). Older artifacts marked
`BUILT_NOT_HARDWARE_TESTED` remain unchanged as historical, hash-verifiable
evidence. That status describes the host build at that time, not the later
hardware test of the assembled image.

| Your task | Starting point |
| --- | --- |
| 🧭 Bring up a different H616 board | [Public porting start](#public-porting-start-for-other-h616-boxes) and [bring-up path](../docs/PORTING.en.md) |
| 🛠️ Construct the T95 release on the host | [Build sequence](#relevant-build-sequence); check private inputs and signing limits |
| 🚀 Install a home server | [Installation guide](../docs/INSTALLATION.en.md); no custom build needed |

**Run on:** the Linux PC, from the repository root, as a normal user; `sudo` only where shown. These examples create host files.

<a id="public-porting-start-for-other-h616-boxes"></a>

## 🧭 Public porting start for other H616 boxes

Do not use the historical T95 assembly recipes for a different, similar H616
board. The public starting path is entirely host-side, requires no private key,
and opens no block devices:

```bash
bash build/setup-h616-porting-host.sh --check
bash build/fetch-h616-porting-sources.sh
bash build/build-h616-fel-egon.sh
```

This creates a volatile `eGON.BT0` FEL diagnostic loader. An SD TOC0 test
should be considered only after UART, PMIC, and DRAM have been confirmed on
the other board. The test is optional, requires your own local key, and may
still fail because of the Secure Boot trust chain:

```bash
bash build/build-h616-toc0-test.sh --key /absolute/path/to/your-key.pem
```

Source commits and security boundaries are documented in
[PORTING_SOURCES.en.md](PORTING_SOURCES.en.md) and
[../docs/PORTING.en.md](../docs/PORTING.en.md).

<a id="relevant-build-sequence"></a>

## 🛠️ Relevant build sequence

<a id="package-v102"></a>

### Package v1.0.2 for 2 GB and 4 GB boards

Run from the repository root on Linux with Bash, GNU coreutils, xz, curl,
awk and e2fsprogs. Leave room for the raw image and its ext4 partition.

```bash
bash build/create-t95-release-asset.sh v1.0.2
(cd release-assets/v1.0.2 && sha256sum -c SHA256SUMS)
```

[The packager](package-t95-v1.0.2.sh) checks the exact public preview
archive and hardening metadata in `release-assets/v1.0.2-4gib-preview.1/`.
It downloads missing inputs, extracts the actual U-Boot and DTB from
the verified image, and embeds the three pinned helpers into the English
installer. Set `T95_ASSETS_DIR` to another empty directory to repeat the
build. Compare all seven outputs before publishing.

### Original v1.0.1 base build

```bash
export REPO=/path/to/t95-h616-axp313a-project
cd "$REPO"

# 1. Prepare the verified Armbian XZ under images/ (host files only)
bash build/prepare-t95-tanix-6.18-source.sh

# 2. Derive the T95-labelled 6.18 DTB from the verified Tanix input.
#    The build keeps AXP313A DCDC3 at 1.36 V in SPL and the Linux DTB.
bash build/build-t95-tanix-6.18-dtb.sh

# 3. Assemble the raw image from loader, DTB, and root filesystem
bash build/assemble-t95-tanix-6.18-ext4-image.sh

# 4. Transform the raw image into a public image without credentials
bash build/harden-t95-release-image.sh t95-tanix-6.18-hardened-YYYYMMDD-HHMMSS

# 5. Audit the hardening result against the private source artifact
export SOURCE_ARTIFACT="$REPO/build/artifacts/t95-tanix-6.18-ext4-image-20260914-101300"
export HARDENED_ARTIFACT="$REPO/build/artifacts/t95-tanix-6.18-hardened-YYYYMMDD-HHMMSS"
bash build/audit-t95-generic-release-image.sh "$HARDENED_ARTIFACT" "$SOURCE_ARTIFACT"

# 6. Only then create the GitHub release assets
T95_RELEASE_ARTIFACT="$HARDENED_ARTIFACT" \
  bash build/create-t95-release-asset.sh v1.0.1
```

The hardening step locks the root account, removes all host keys and root
account backups, creates host keys before `ssh.service`, replaces Armbian's
post-SSH key regeneration, and scrubs free ext4 blocks. The audit then searches
the complete output image for payloads from the private source artifact. The
result is a **generic** download image that cannot be logged into directly. It
is personalized locally before writing to SD with
`tools/provision-t95-release-image.sh`.

Input hashes, exact artifacts, and the non-reproducible signature boundary of
the TOC0 loader are documented in `docs/RELEASE.en.md`. The loader is based on
U-Boot `v2024.04`/`25049ad560826f7dc1c4740883b0016014a59789` and TF-A
`v2.10`/`b6c0948400594e3cc4dbb5a4ef04b815d2675808`.

<a id="ram-v102"></a>

## 4 GiB preview for H616-T95MAX-AXP313A-V3.0

[Patch 0004](patches/0004-t95-h616-toc0-ram-probe.patch) · [RAM tests on both variants](../docs/VALIDATION.en.md#ram-v102) · [Archived preview notes](PREVIEW_RELEASE_NOTES.md) · [Package v1.0.2](#package-v102)

The generic v1.0.1 image uses a TOC0 header without an eGON DRAM size
field. In this case U-Boot v2024.04 probes at most 2 GiB. Patch 0004
raises the probe ceiling to 4 GiB for H616 with TOC0 and AArch64. U-Boot
passes the detected size to Linux. The signed SPL, TF-A, device trees, and
Linux partition stay byte-identical. This build needs no private key.

```bash
bash build/build-t95-4gib-preview.sh
```

The script first reproduces the original loader byte for byte using v1.0.1
components. Toolchain differences can cause this check to fail. The reference
build uses Ubuntu 26.04, AArch64 GCC 15.2.0 and Binutils 2.46. It then
checks the preview loader and filesystem and compares the decompressed
image with the raw image. Outputs go to `release-assets/v1.0.2-4gib-preview.1/`.

The preview command remains available to reproduce older tests. See
[the current instructions](../docs/INSTALLATION.en.md) for v1.0.2.

```bash
bash tools/install-t95-4gib-preview.sh --local release-assets/v1.0.2-4gib-preview.1
```

After changing a helper, update its SHA-256 in `tools/install-t95-release.sh`
and the launcher's digest in `tools/install-t95-4gib-preview.sh`. Rebuild the
bundle and update its checksum in both languages of the installation guide,
release notes and validation matrix. Run `python3 -m unittest discover -s tests -v`.
For a new base, review how Armbian sources `/root/.not_logged_in_yet` before
updating the expected first-login script digest in the provisioning tool.

<a id="private-signing-key"></a>

## 🔒 Private signing key

`build/keys/` is never published. The existing TOC0 loader was signed with a
local experimental key. This key is not required to use the supplied release
image and must not become part of a GitHub repository. A bit-identical rebuild
of the signed binary is impossible without it. Do not use a replacement key
without a separate analysis of the Secure Boot trust chain.

<a id="historical-diagnostic-tools"></a>

## 🗃️ Historical diagnostic tools

The remaining `build/build-t95-*.sh` scripts and notes document the gradual
path through FEL, U-Boot, AC300, and older kernel experiments. They are not an
update mechanism for the current server SD card. Their results and limitations
are summarized in the public [test matrix](../docs/VALIDATION.en.md); the full
laboratory journal remains private.
