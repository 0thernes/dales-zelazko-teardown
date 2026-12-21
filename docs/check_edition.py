"""Check the release declarations, annotated tag and optional GitHub release response."""
from __future__ import annotations

import argparse
from datetime import date
import hashlib
import json
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]
TRIPLE = r"(?:0|[1-9][0-9]*)(?:\.(?:0|[1-9][0-9]*)){2}"


def require(test, reason):
    if not test:
        raise ValueError(reason)


def single(pairs):
    obj = {}
    for name, value in pairs:
        require(name not in obj, f"Duplicate JSON key {name}")
        obj[name] = value
    return obj


def declarations(root):
    version = (root / "VERSION").read_text(encoding="utf8").strip()
    require(re.fullmatch(TRIPLE, version), "Invalid VERSION")
    for name in ("codemeta.json", ".zenodo.json"):
        record = json.loads((root / name).read_bytes(), object_pairs_hook=single)
        if name == ".zenodo.json":
            # This project leaves the edition to the release tag in Zenodo.
            require(record["title"] == "dales-zelazko-teardown",
                    "Unexpected deposit title")
            if "version" not in record:
                continue
        require(record.get("version") == version, f"Different version in {name}")
    # Check this repository's literal top-level CFF fields. Full schema checks are separate.
    cff = (root / "CITATION.cff").read_text(encoding="utf8")
    lines = re.findall(r"^version:(.*)$", cff, re.M)
    require([s.strip() for s in lines] == [f'"{version}"'], "Wrong or duplicate CFF version")
    text = (root / "CHANGELOG.md").read_text(encoding="utf8")
    headings = list(re.finditer(r"^## \[([^\]]+)\](.*)$", text, re.M))
    require(headings and headings[0][1] == "Unreleased", "Missing Unreleased heading")
    releases = headings[1:]
    require(releases and releases[0][1] == version, "First version heading disagrees")
    versions = [m[1] for m in releases]
    require(len(versions) == len(set(versions)), "Duplicate version heading")
    match = re.fullmatch(r" - (\d{4}-\d{2}-\d{2})", releases[0][2])
    require(match, "Missing changelog date")
    date.fromisoformat(match[1])
    dates = re.findall(r"^date-released:(.*)$", cff, re.M)
    require([s.strip() for s in dates] == [f'"{match[1]}"'], "CFF and changelog dates differ")
    end = releases[1].start() if len(releases) > 1 else len(text)
    notes = text[releases[0].end():end].strip()
    require(notes, "Empty release notes")
    return version, notes


def annotated_tag(root, version):
    def git(*args):
        return subprocess.check_output(["git", *args], cwd=root, text=True).strip()

    latest = max(
        (v for v in git("tag", "--list", "v*").splitlines()
         if re.fullmatch("v" + TRIPLE, v)),
        key=lambda v: tuple(map(int, v[1:].split("."))),
        default=None,
    )
    require(latest == "v" + version, "Latest stable tag disagrees or tags are missing")
    ref = "refs/tags/" + latest
    require(git("cat-file", "-t", ref) == "tag", "Expected an annotated tag")
    commit = git("rev-parse", "--verify", ref + "^{commit}")
    git("merge-base", "--is-ancestor", commit, "HEAD")
    require(git("show", commit + ":VERSION") == version, "Tag has a different VERSION")
    return commit


def github_release(path, version, notes, downloads):
    release = json.loads(path.read_bytes(), object_pairs_hook=single)
    require(release["draft"] is False and release["prerelease"] is False, "Unpublished or preview")
    require(release["tag_name"] == "v" + version, "Wrong release tag")
    suffix = ("Verify: `sha256sum -c SHA256SUMS` and, for public repos, "
              "`gh attestation verify <file> --repo 0thernes/dales-zelazko-teardown`.")
    body = release["body"].replace("\r\n", "\n").strip()
    require(body.startswith(notes) and body[len(notes):].strip() == suffix, "Release notes differ")
    prefix = "dales-zelazko-teardown-v" + version + "-source."
    expected = {prefix + "tar.gz", prefix + "zip", "SHA256SUMS"}
    assets = release["assets"]
    require(len(assets) == 3 and {a["name"] for a in assets} == expected, "Asset list differs")
    hashes = {}
    for item in assets:
        name = item["name"]
        data = (downloads / name).read_bytes()
        hashes[name] = hashlib.sha256(data).hexdigest()
        require(item["digest"] == "sha256:" + hashes[name], f"Wrong asset digest for {name}")
    listed = "".join(hashes[n] + "  " + n + "\n" for n in sorted(expected - {"SHA256SUMS"}))
    require((downloads / "SHA256SUMS").read_bytes() == listed.encode(), "Checksum list differs")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--release-json", type=Path)
    parser.add_argument("--downloads", type=Path)
    args = parser.parse_args()
    if bool(args.release_json) != bool(args.downloads):
        parser.error("Supply both --release-json and --downloads or neither")
    v, section = declarations(ROOT)
    print("Consistent metadata for", "v" + v, "at", annotated_tag(ROOT, v))
    if args.release_json:
        github_release(args.release_json, v, section, args.downloads)
        print("Published notes and three asset digests agree with the release records.")
