"""Compare the three v0.1.2 source distributions without extracting or executing them.

Usage: python -I -B docs/verify_v012.py DIRECTORY
The expected filenames and attestation commands are in release-verification.md.
"""
from __future__ import annotations

import hashlib
import io
from pathlib import Path
import sys
import tarfile
import zipfile

RELEASE = "dales-zelazko-teardown-v0.1.2-source"
ASSETS = {
    RELEASE + ".tar.gz": "1a65dec7cf430fdaa41085e6bfbfe513d2eca37a6d5739fd0c818e214fea4515",
    RELEASE + ".zip": "4420beb722a5b07497ccc0edf1a28589bd49c16eb46df6648233bb4445dd4e56",
    "SHA256SUMS": "d309b61248c274ff125ad386b9aa79360e3b6b967877d8c75b8db6c10d0497df",
    "zenodo-25075025.zip": "d3011467542fa6b93ffefe4c430b3fe2a00985e5c9d6283f6b719a5fcd92c300",
}
TREE = "4108d3d2c676be6d6856b5b879ed0aa4848c39aa4d9c107e85615253b9bb6cab"


def sha(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def require(test: bool, message: str) -> None:
    if not test:
        raise ValueError(message)


def members(data: bytes, zipped: bool) -> dict[str, str]:
    result = {}
    roots = set()

    def record(name: str, content: bytes) -> None:
        parts = name.split("/")
        require(len(parts) > 1 and not {"", ".", ".."}.intersection(parts), "Invalid path")
        roots.add(parts[0])
        key = "/".join(parts[1:])
        require(key not in result, "Repeated path: " + key)
        result[key] = sha(content)

    if zipped:
        with zipfile.ZipFile(io.BytesIO(data)) as archive:
            for member in archive.infolist():
                if not member.is_dir():
                    record(member.filename, archive.read(member))
    else:
        with tarfile.open(fileobj=io.BytesIO(data), mode="r:gz") as archive:
            for member in archive:
                if member.isdir():
                    continue
                require(member.isfile(), "Unexpected tar entry")
                with archive.extractfile(member) as stream:
                    record(member.name, stream.read())
    require(len(roots) == 1 and len(result) == 194, "Unexpected source inventory")
    return result


def verify(directory: Path) -> None:
    files = {}
    for name, expected in ASSETS.items():
        path = directory / name
        require(path.is_file() and path.stat().st_size < 2_000_000, "Missing or large file: " + name)
        data = path.read_bytes()
        require(sha(data) == expected, "SHA-256 mismatch: " + name)
        files[name] = data
    expected_sums = "".join(
        ASSETS[name] + "  " + name + "\n" for name in sorted(files) if name.startswith(RELEASE)
    )
    require(files.pop("SHA256SUMS") == expected_sums.encode("ascii"), "Release hash list changed")
    reference = None
    for name, data in files.items():
        rows = members(data, name.endswith(".zip"))
        digest = sha("".join(rows[path] + "  " + path + "\n" for path in sorted(rows)).encode())
        require(digest == TREE, "Different file inventory: " + name)
        if reference is None:
            reference = rows
        require(rows == reference, "Different source bytes: " + name)
        print(f"{name}: {len(rows)} files, inventory SHA-256 {digest}")
    print("Verified v0.1.2 archive contents. Check GitHub attestations separately.")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("Pass the directory containing the four release files.")
    verify(Path(sys.argv[1]))
