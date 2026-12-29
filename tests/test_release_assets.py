"""Cross-check release documents, installer pins and the optional upload set."""
import hashlib
from pathlib import Path
import subprocess
import unittest

ROOT = Path(__file__).resolve().parents[1]
VERSION = "v1.0.2"
ASSETS = ROOT / "release-assets" / VERSION
INSTALLER = f"install-t95-{VERSION}.sh"
IMAGE = f"T95-H616-AXP313A-Armbian-26.8.4-6.18.48-{VERSION}.img.xz"
LAUNCHER = ROOT / "tools" / "install-t95-release.sh"


class ReleaseTests(unittest.TestCase):
    def test_command_is_consistent_across_languages(self):
        commands = set()
        for name in ("INSTALLATION", "GITHUB_RELEASE_NOTES"):
            for ext in (".md", ".en.md"):
                text = (ROOT / "docs" / (name + ext)).read_text()
                lines = [line for line in text.splitlines() if line.startswith("t95=$(curl")]
                self.assertEqual(len(lines), 1)
                commands.add(lines[0])
        self.assertEqual(len(commands), 1)
        command = commands.pop()
        self.assertIn(f"/releases/download/{VERSION}/{INSTALLER}", command)
        self.assertRegex(command, r"sha256sum -c .*'[0-9a-f]{64}  -'")
        subprocess.run(["bash", "-n", "-c", command], check=True)

    def test_launcher_defaults_to_both_boards(self):
        result = subprocess.check_output(["bash", LAUNCHER, "--version"], text=True)
        self.assertIn("2 GB / 4 GB", result)
        self.assertTrue(result.strip().endswith(VERSION))

    @unittest.skipUnless(ASSETS.is_dir(), "build release assets first")
    def test_upload_set(self):
        expected = {IMAGE, INSTALLER, "HARDENING-METADATA.txt", "RELEASE-MANIFEST.txt",
                    "T95-H616-AXP313A-u-boot-sunxi-with-spl.bin", "T95-H616-AXP313A-tanix-6.18.dtb"}
        self.assertEqual({p.name for p in ASSETS.iterdir()}, expected | {"SHA256SUMS"})
        self.assertTrue(all(p.is_file() and not p.is_symlink() for p in ASSETS.iterdir()))
        entries = (ASSETS / "SHA256SUMS").read_text().splitlines()
        self.assertEqual(len(entries), len(expected))
        self.assertEqual({line.split("  ", 1)[1] for line in entries}, expected)
        subprocess.run(["sha256sum", "--quiet", "-c", "SHA256SUMS"], cwd=ASSETS, check=True)
        manifest = dict(line.split("=", 1) for line in
                        (ASSETS / "RELEASE-MANIFEST.txt").read_text().splitlines())
        self.assertEqual(manifest["release_id"], VERSION)
        self.assertEqual(manifest["image_compressed"], IMAGE)
        self.assertEqual(manifest["image_state"], "generic_root_locked")
        self.assertEqual(manifest["installer"], INSTALLER)
        bundle = (ASSETS / INSTALLER).read_bytes()
        digest = hashlib.sha256(bundle).hexdigest()
        self.assertEqual(manifest["installer_sha256"], digest)
        for helper in ("provision-t95-release-image.sh", "write-t95-provisioned-image-to-sd.sh",
                       "t95-first-login.sh"):
            self.assertIn((ROOT / "tools" / helper).read_bytes(), bundle)
        for ext in (".md", ".en.md"):
            for name in ("INSTALLATION", "GITHUB_RELEASE_NOTES", "VALIDATION"):
                self.assertIn(digest, (ROOT / "docs" / (name + ext)).read_text())
        launcher = LAUNCHER.read_text()
        for field in ("image_compressed_sha256", "image_uncompressed_sha256"):
            self.assertIn(manifest[field], launcher)
        for name, field in ((IMAGE, "image_compressed"), (INSTALLER, "installer"),
                            (manifest["dtb_filename"], "dtb"), (manifest["loader_filename"], "loader")):
            self.assertIn(f"{manifest[field + '_sha256']}  {name}", entries)
        subprocess.run(["bash", "-n", ASSETS / INSTALLER], check=True)


if __name__ == "__main__":
    unittest.main()
