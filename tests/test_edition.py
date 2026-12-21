"""Negative controls on temporary copies of this project's release declarations."""
import json
from pathlib import Path
import shutil
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "docs"))
from check_edition import declarations  # noqa: E402


class ReleaseConsistency(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        for name in ("VERSION", "codemeta.json", ".zenodo.json", "CITATION.cff", "CHANGELOG.md"):
            shutil.copyfile(ROOT / name, self.root / name)
        self.version, _ = declarations(self.root)

    def reject(self, name, contents, reason):
        (self.root / name).write_text(contents, encoding="utf8")
        with self.assertRaisesRegex(ValueError, reason):
            declarations(self.root)

    def test_bad_version(self):
        self.reject("VERSION", "01.2.3\n", "Invalid VERSION")

    def test_conflicting_version(self):
        for name in ("codemeta.json", ".zenodo.json"):
            with self.subTest(name=name):
                data = json.loads((self.root / name).read_bytes())
                data["version"] = self.version + ".0"
                self.reject(name, json.dumps(data), "Different version")
                shutil.copyfile(ROOT / name, self.root / name)

    def test_duplicate_json_key(self):
        self.reject("codemeta.json", '{"version":"0","version":"1"}', "Duplicate JSON key")

    def test_duplicate_cff(self):
        text = (self.root / "CITATION.cff").read_text(encoding="utf8")
        self.reject("CITATION.cff", text + '\nversion: "0.0.0"\n', "duplicate CFF version")

    def test_duplicate_heading(self):
        text = (self.root / "CHANGELOG.md").read_text(encoding="utf8")
        self.reject("CHANGELOG.md", text + f"\n## [{self.version}]\n", "Duplicate version")

    def test_empty_notes(self):
        text = (self.root / "CHANGELOG.md").read_text(encoding="utf8")
        first = text.index(f"## [{self.version}]")
        self.reject("CHANGELOG.md", text[:text.index("\n", first)], "Empty release notes")


if __name__ == "__main__":
    unittest.main()
