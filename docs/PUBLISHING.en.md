<a id="github-publishing-checklist"></a>

# 🌐 GitHub publishing checklist

[Deutsch](PUBLISHING.md) | **English**

This checklist separates public tools and documentation from forensic data,
private artifacts, and personalized system states.

| Phase | Required result |
| --- | --- |
| 🔎 [Review sources](#public-source-set) | Approved files only; private images and keys remain local |
| 📦 [Check release assets](#approve-a-release-asset) | Hardening, hashes, and documented hardware acceptance |
| 🌐 [Publish](#publish-documentation-and-release-description-together) | Merge → tag → draft → publish → check downloads |

**Run on:** the Linux PC, in the local repository copy; for maintainers. Adapt paths and private inputs before running examples.

<a id="public-source-set"></a>

## 📁 Public source set

A new, clean repository should contain:

- `README.md`, `.gitignore`, approved files under `docs/`, `build/`, and
  `tools/`, including hardening and personalization scripts;
- `docs/BACKUP.en.md` without a personal backup image;
- four sanitized photos under `docs/images/`;
- a license selected by the maintainer;
- the seven files in a freshly generated `release-assets/v1.0.2/` directory as
  GitHub **release assets**, not Git commits.

Before the first push, check a fresh copy:

```bash
git status --ignored
git ls-files
rg -n -i 'password|passwd|authorized_keys|private key|BEGIN.*PRIVATE' .
```

Matches may refer only to hardening descriptions, placeholders, and notes on
the excluded TOC0 signing key. Do not publish usernames, local paths,
passwords, private keys, SSH host keys, IP/MAC captures, or personalized image
files.

<a id="never-publish"></a>

## 🔒 Never publish

- `build/keys/`, `backups/`, `captures/`, `evidence/`, `Archiv/`, `.agents/`,
  `.codex/`, `AGENTS.md`, `T95_Armbian.txt`, or private laboratory journals;
- `build/work/`, `build/sources/`, historical `build/artifacts/`, downloaded
  or raw images, and every image personalized with an individual password,
  including its `.t95-provisioned-manifest`;
- eMMC or SD backups after first-run setup, as they may contain accounts, host
  keys, and private configuration.

`.gitignore` prevents common mistakes but does not replace checking
`git status --ignored`.

<a id="approve-a-release-asset"></a>

## ✅ Approve a release asset

Use the [v1.0.2 packaging procedure](RELEASE.en.md#create-public-release-assets)
to reproduce the seven files. A clean checkout needs the pinned Preview 1
archive and metadata, locally or through GitHub. The package builder preserves
the XZ stream and checks the loader, DTB, raw image and generic filesystem.
For a new base filesystem, repeat the full hardening audit against the
private source as described in the [build guide](../build/README.en.md).

Run these checks from the repository root before uploading.

```bash
python3 -m unittest discover -s tests -v
cd release-assets/v1.0.2
sha256sum -c SHA256SUMS
xz -t *.img.xz
bash install-t95-v1.0.2.sh --version
```

For an offline test, run `bash install-t95-v1.0.2.sh --local .` and press
Enter at the write prompt. Keep all personal copies outside the upload folder.

<a id="publish-documentation-and-release-description-together"></a>

## 🌐 Publish documentation and release description together

1. Review the [test scope](VALIDATION.en.md#ram-v102), licenses and
   [English](GITHUB_RELEASE_NOTES.en.md) and [German](GITHUB_RELEASE_NOTES.md)
   release text. Check that the installer SHA-256 matches each command.
2. Merge the reviewed release branch into `main`. Use the reviewed commit
   for the new tag `v1.0.2`. Keep the existing preview tag and release intact.
3. Create a GitHub release draft for `v1.0.2`. Use the English heading as the
   title and the following text as the description. Attach **all seven files**
   listed in the [release guide](RELEASE.en.md#create-public-release-assets)
   directly from `release-assets/v1.0.2/`. This is a regular release.
4. After publication, download the assets into an empty folder and verify
   `SHA256SUMS`. Test the public command as a regular user and stop before
   writing a card. Check both guide links, the board photos and the test report.
   The public download links only work after the release goes live.

<a id="license-and-upstream-review"></a>

## 📄 License and upstream review

Before publishing, select a suitable license and separately review licensing
obligations for Armbian, Linux, TF-A, U-Boot, and reused patch fragments. This
document is not legal advice.
