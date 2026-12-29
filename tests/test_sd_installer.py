"""Offline checks for the SD installer. No device, root or release archive needed."""
import hashlib
from pathlib import Path
import subprocess
import tempfile
import unittest

TOOLS = Path(__file__).resolve().parents[1] / "tools"
FIRST_LOGIN = TOOLS / "t95-first-login.sh"


class InstallerTests(unittest.TestCase):
    def test_pinned_scripts_match_checkout(self):
        launcher = TOOLS / "install-t95-release.sh"
        wrapper = TOOLS / "install-t95-4gib-preview.sh"
        for script, parent in (
            (launcher, wrapper),
            (FIRST_LOGIN, launcher),
            (TOOLS / "provision-t95-release-image.sh", launcher),
            (TOOLS / "write-t95-provisioned-image-to-sd.sh", launcher),
        ):
            with self.subTest(script=script.name):
                digest = hashlib.sha256(script.read_bytes()).hexdigest()
                self.assertIn(digest, parent.read_text())

    def run_setup(self, answers, fail=False):
        # Run the first-login hook with a miniature zone table and isolated
        # configuration. Never run armbian-firstlogin itself on the PC.
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            (root / "zone.tab").write_text("DE +5230+01322 Europe/Berlin\n")
            options = ["de_DE.UTF-8 UTF-8", "fr_FR.UTF-8 UTF-8", "en_US.UTF-8 UTF-8"]
            (root / "SUPPORTED").write_text("\n".join(options) + "\n")
            (root / "locale.gen").write_text("# " + "\n# ".join(options) + "\n")
            (root / "Europe").mkdir()
            (root / "Europe/Berlin").touch()
            hook = (FIRST_LOGIN.read_text()
                    .replace("/etc/", "./")
                    .replace("/usr/share/zoneinfo/", "./")
                    .replace("/usr/share/i18n/", "./"))
            mocks = r"""
                curl() { touch unexpected-network; return 1; }
                tzselect() { echo 'Manual time zone' >&2; echo Europe/Berlin; }
                atomic_write() { mv -- "$1" "$2"; }
                timeout() {
                    printf '%s\n' "$*" >> operations
                    [[ $1 == -k && $2 == 5s ]] || exit 99
                    if [[ $FAIL == yes ]]; then return 124; fi
                    case $4 in
                        locale-gen|timedatectl) return 0 ;;
                        *) exit 98 ;;
                    esac
                }
                update-locale() { printf '%s\n' "$@" > locale.conf.tmp; }
                set_timezone_and_locales() { curl; }
            """
            result = subprocess.run(
                ["bash", "-c", mocks + hook + "\nset_timezone_and_locales"],
                cwd=root, input=answers, capture_output=True, text=True, timeout=5,
                env={"PATH": "/usr/bin:/bin", "FAIL": "yes" if fail else "no"},
            )
            self.assertFalse((root / "unexpected-network").exists())
            files = {f.name: f.read_text() for f in root.iterdir() if f.is_file()}
            return result, files

    def test_manual_choice_and_retry(self):
        result, files = self.run_setup("99\n1\n")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("Enter a number", result.stderr)
        self.assertEqual(files["timezone"], "Europe/Berlin\n")
        self.assertIn("LANG=de_DE.UTF-8", files["locale.conf"])
        self.assertIn("de_DE.UTF-8 UTF-8", files["locale.gen"].splitlines())
        self.assertIn("locale-gen --keep-existing", files["operations"])

    def test_language_can_differ_from_country(self):
        result, files = self.run_setup("3\n2\n")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("LANG=fr_FR.UTF-8", files["locale.conf"])
        self.assertEqual(files["timezone"], "Europe/Berlin\n")

    def test_no_default_on_disconnect(self):
        result, files = self.run_setup("")
        self.assertNotEqual(result.returncode, 0)
        self.assertNotIn("operations", files)
        self.assertNotIn("locale.conf", files)

    def test_timeouts_allow_account_setup_to_finish(self):
        result, files = self.run_setup("2\n", fail=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("sudo dpkg-reconfigure tzdata", result.stderr)
        self.assertIn("sudo dpkg-reconfigure locales", result.stderr)
        self.assertNotIn("locale.conf", files)


if __name__ == "__main__":
    unittest.main()
