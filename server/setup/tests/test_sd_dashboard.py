"""Exercise the login module with controlled sysfs and journal responses."""
import os
from pathlib import Path
import re
import subprocess
import tempfile
import textwrap
import time
import unittest


MODULE = Path(__file__).resolve().parents[2] / "ssh-dashboard/95-sd-card-stats"
BOOT_ID = Path("/proc/sys/kernel/random/boot_id").read_text().strip().replace("-", "")
SD_DETECTION = ["mmc3: new ultra high speed SDR104 SDXC card at address 59b4",
                "mmcblk0: mmc3:59b4 SN128 119 GiB"]


class SDDashboardTests(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.fixture = Path(directory.name)
        self.env = {
            "PATH": f"{self.fixture}:{os.defpath}", "LC_ALL": "C", "T95_FIXTURE": directory.name,
            "T95_BOOT_ID": BOOT_ID, "T95_ROOT_PARTITION": "mmcblk0p1",
        }
        card = self.fixture / "mmc7:0001"
        card.mkdir()
        (card / "type").write_text("SD\n")
        self.disk_stat = self.fixture / "mmcblk0/stat"
        self.disk_stat.parent.mkdir()
        self.lifetime = self.fixture / "ext4/mmcblk0p1/lifetime_write_kbytes"
        self.lifetime.parent.mkdir(parents=True)
        self.command("findmnt", '''
            case " $* " in
                *" --raw "*) printf '179:1\\n' ;;
                *) printf '179:1  \\n' ;;
            esac
        ''')
        self.command("readlink", '''
            case "$3" in
                /sys/dev/block/179:1) echo "$T95_FIXTURE/mmcblk0/$T95_ROOT_PARTITION" ;;
                /sys/block/mmcblk0) echo "$T95_FIXTURE/mmcblk0" ;;
                /sys/block/mmcblk0/device) echo "$T95_FIXTURE/mmc7:0001" ;;
                /sys/fs/ext4/*) /usr/bin/readlink "$1" "$2" "$T95_FIXTURE/ext4/${3#/sys/fs/ext4/}" ;;
                *) exit 1 ;;
            esac
        ''')
        self.command("df", 'echo "/dev/mmcblk0p1 117G 10G 107G 9% /"')
        self.command("journalctl", '''
            case " $* " in
                *" --boot=$T95_BOOT_ID "*) boot=current ;;
                *" --boot=$T95_BOOT_ID-1 "*) boot=previous ;;
                *) exit 2 ;;
            esac
            printf '%s\\n' "$boot" >> "$T95_FIXTURE/calls"
            cat "$T95_FIXTURE/$boot" || exit 1
            if [ "$T95_DENY" = "$boot" ]; then
                echo 'Hint: You are currently not seeing messages from the system.' >&2
            fi
            if [ "$T95_HANG" = "$boot" ]; then
                trap '' TERM
                sleep 10
            fi
        ''')

    def command(self, name, script):
        command = self.fixture / name
        command.write_text("#!/bin/sh\n" + textwrap.dedent(script) + "\n")
        command.chmod(0o755)

    def journal(self, boot, messages):
        (self.fixture / boot).write_text("".join(
            f"2026-11-09T11:00:{second:02d}+01:00 kernel: {message}\n"
            for second, message in enumerate(messages)))

    def login(self):
        result = subprocess.run(["/bin/bash", str(MODULE)], env=self.env, capture_output=True,
                                text=True, check=True, timeout=4)
        self.assertEqual(result.stderr, "")
        self.assertIn("Laufwerksübersicht", result.stdout)
        return result.stdout

    def assert_unavailable(self, output, boot):
        self.assertIn(f"{boot}\x1b[0m\n "
                      "\x1b[1;33mSD status    \x1b[0m: \x1b[1;33mCheck unavailable\x1b[0m", output)

    def test_write_total_uses_persistent_root_counter_without_adding_boot_writes(self):
        self.disk_stat.write_text("0 0 0 0 0 0 1048576 0 0 0 0\n")
        self.lifetime.write_text("5000000\n")
        output = self.login()
        self.assertIn("536.87 MB (since boot)", output)
        self.assertIn("5.12 GB (since filesystem creation)", output)

        self.disk_stat.write_text("0 0 0 0 0 0 0 0 0 0 0\n")
        output = self.login()
        self.assertIn("0.00 MB (since boot)", output)
        self.assertIn("5.12 GB (since filesystem creation)", output)

    def test_write_units_scale_at_decimal_boundaries(self):
        for sectors, kib, boot, total in (
                (1_951_172, 975_586, "999.00 MB", "999.00 MB"),
                (1_953_125, 976_563, "1.00 GB", "1.00 GB"),
                (1_951_171_875, 975_585_938, "999.00 GB", "999.00 GB"),
                (1_953_125_000, 976_562_500, "1.00 TB", "1.00 TB")):
            with self.subTest(boot=boot, total=total):
                self.disk_stat.write_text(f"0 0 0 0 0 0 {sectors} 0 0 0 0\n")
                self.lifetime.write_text(f"{kib}\n")
                output = self.login()
                self.assertIn(f"{boot} (since boot)", output)
                self.assertIn(f"{total} (since filesystem creation)", output)

    def test_terabyte_total_uses_german_decimal_comma(self):
        self.env.pop("LC_ALL")
        self.env["LANG"] = "de_DE.UTF-8"
        self.lifetime.write_text("1386718750\n")
        self.assertIn("1,42 TB (seit Dateisystem-Erstellung)", self.login())

    def test_missing_or_invalid_total_is_unavailable_without_hiding_boot_writes(self):
        self.env.pop("LC_ALL")
        self.env["LANG"] = "de_DE.UTF-8"
        self.disk_stat.write_text("0 0 0 0 0 0 2097152 0 0 0 0\n")
        for value in (None, "invalid\n"):
            with self.subTest(value=value):
                if value is not None:
                    self.lifetime.write_text(value)
                output = self.login()
                self.assertIn("1,07 GB (seit letztem Start)", output)
                self.assertIn("SD-Total     \x1b[0m: \x1b[0;33mNicht verfügbar", output)
        self.lifetime.write_text("0\n")
        self.assertIn("0,00 MB (seit Dateisystem-Erstellung)", self.login())

    def test_current_and_previous_use_their_own_host_and_count_once_per_message(self):
        self.journal("current", [
            "mmc7: Timeout waiting for hardware interrupt",
            "mmc7: CRC error",
            "mmcblk0: error -84 transferring data",
            "blk_update_request: I/O error, dev mmcblk0, sector 123",
            "Buffer I/O error on dev mmcblk0p1, logical block 0",
            "critical medium error, dev mmcblk0, sector 321",
            "mmcblk0: recovery failed!",
            "EXT4-fs error (device mmcblk0p1): I/O error reading directory block",
            "mmc3: Timeout waiting for hardware interrupt",
            "mmc7: maximum timeout value is 1s",
            "Buffer I/O error on dev sda1, logical block 0",
            "Buffer I/O error on dev mmcblk01, logical block 0",
            "I/O error, dev mmcblk2, sector 123",
            "EXT4-fs error (device mmcblk2p1): error reading directory block",
            "EXT4-fs (mmcblk0p1): mounted filesystem with opts: errors=remount-ro",
            "Buffer I/O error, logical block 0",
        ])
        self.journal("previous", ["mmc3: error -110 whilst initialising SD card", *SD_DETECTION,
                                  "mmc7: CRC error"])
        output = self.login()
        self.assertIn("CRITICAL: 7 detected (last 2026-11-09T11:00:06+01:00)", output)
        self.assertIn("\x1b[1;31mCRITICAL: 1 detected (last 2026-11-09T11:00:07+01:00)\x1b[0m", output)
        self.assertIn("WARNING: 1 detected (last 2026-11-09T11:00:00+01:00)", output)
        self.assertEqual(output.count("0 detected"), 1)
        self.assertNotIn("sector 123", output)
        self.assertEqual((self.fixture / "calls").read_text().splitlines(), ["current", "previous"])

    def test_clean_boots_report_zero_in_german(self):
        self.env.pop("LC_ALL")
        self.env["LANG"] = "de_DE.UTF-8"
        self.journal("current", ["EXT4-fs (mmcblk0p1): mounted filesystem"])
        self.journal("previous", SD_DETECTION)
        output = self.login()
        self.assertIn("Aktueller Start", output)
        self.assertIn("Voriger Journalstart", output)
        self.assertEqual(output.count("\x1b[0;92m0 erkannt\x1b[0m"), 4)
        sd_rows = [line for line in output.splitlines() if "SD-I/O/MMC" in line or "SD-ext4" in line]
        self.assertEqual(len(sd_rows), 4)
        for row in sd_rows:
            self.assertTrue(row.startswith(" \x1b[1;33m"))
            plain = re.sub(r"\x1b\[[0-9;]+m", "", row)
            self.assertEqual(plain.index(":"), " Configuration:".index(":"))

    def test_warning_color_turns_red_at_three_matches_in_one_boot(self):
        self.journal("current", ["mmc7: CRC error"] * 2)
        self.journal("previous", SD_DETECTION + ["mmc3: CRC error"] * 3)
        output = self.login()
        self.assertIn("\x1b[1;33mWARNING: 2 detected", output)
        self.assertIn("\x1b[1;31mCRITICAL: 3 detected", output)

    def test_current_requires_root_partition_and_sd_type(self):
        self.journal("current", ["mmcblk0: error -110"])
        self.journal("previous", SD_DETECTION)
        self.disk_stat.write_text("0 0 0 0 0 0 1048576 0 0 0 0\n")
        self.lifetime.write_text("5000000\n")
        self.env["T95_ROOT_PARTITION"] = "mmcblk01"
        output = self.login()
        self.assert_unavailable(output, "Current boot")
        self.assertNotIn("SD-Writes", output)
        self.assertNotIn("SD-Total", output)
        self.env["T95_ROOT_PARTITION"] = "mmcblk0p1"
        (self.fixture / "mmc7:0001/type").write_text("MMC\n")
        output = self.login()
        self.assert_unavailable(output, "Current boot")
        self.assertNotIn("SD-Writes", output)
        self.assertNotIn("SD-Total", output)

    def test_historical_mapping_requires_unambiguous_sd_detection(self):
        self.journal("current", ["Kernel initialized"])
        for previous in (["mmcblk0: error -110"],
                         ["mmc3: new high speed MMC card at address 59b4", SD_DETECTION[1]],
                         [*SD_DETECTION, "mmcblk0: mmc7:0001 OTHER 119 GiB"],
                         [*SD_DETECTION, "mmc3: new SDHC card at address 0001"]):
            with self.subTest(previous=previous):
                self.journal("previous", previous)
                self.assert_unavailable(self.login(), "Previous journal boot")

    def test_empty_missing_and_partially_readable_journals_are_unavailable(self):
        self.journal("current", [])
        output = self.login()
        self.assert_unavailable(output, "Current boot")
        self.assert_unavailable(output, "Previous journal boot")
        self.assertNotIn("0 detected", output)
        self.journal("current", ["mmcblk0: error -110"])
        self.env["T95_DENY"] = "current"
        output = self.login()
        self.assert_unavailable(output, "Current boot")
        self.assertNotIn("1 detected", output)

    def test_partial_output_on_timeout_is_discarded_and_previous_boot_still_runs(self):
        self.journal("current", ["I/O error, dev mmcblk0, sector 123"])
        self.journal("previous", SD_DETECTION)
        self.env["T95_HANG"] = "current"
        started = time.monotonic()
        output = self.login()
        self.assertLess(time.monotonic() - started, 3)
        self.assert_unavailable(output, "Current boot")
        self.assertEqual(output.count("0 detected"), 2)
        self.assertNotIn("CRITICAL", output)
