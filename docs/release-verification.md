# Verify the v0.1.2 source release

[Release](https://github.com/0thernes/dales-zelazko-teardown/releases/tag/v0.1.2) · [Source revision](https://github.com/0thernes/dales-zelazko-teardown/tree/b960784de1697cbf4ebec21b9524abe8fa1b8a2c) · [Zenodo deposit](https://doi.org/10.5281/zenodo.25075025) · [Proof replay](../REPLICATION.md)

The changelog dates v0.1.2 to 10 December 2026. GitHub published the release at 00:32 UTC on 11 December. The annotated tag resolves to commit **b960784de1697cbf4ebec21b9524abe8fa1b8a2c**. The release packages are source distributions. They include the manuscript sources and earlier evidence logs. Run the proof and numerical tests separately to evaluate the claims.

## Download and compare

Run these commands from a trusted checkout containing [verify_v012.py](verify_v012.py). The helper was added after the release. Use a new download directory, Python 3.12 and the GitHub CLI.

~~~sh
mkdir release-check
gh release download v0.1.2 --repo 0thernes/dales-zelazko-teardown --dir release-check
curl --fail --location --output release-check/zenodo-25075025.zip https://zenodo.org/api/records/25075025/files/0thernes/dales-zelazko-teardown-v0.1.2.zip/content
python -I -B docs/verify_v012.py release-check
~~~

The comparison checks the SHA-256 of the four downloads, the published checksum list and the names and exact bytes of 194 files in each source archive. It reads members in memory without extraction. The GitHub and Zenodo ZIP containers differ. Their contents agree after removing the enclosing directory. Archive times, directory entries and file modes are outside this comparison.

On 20 December 2026, the three file inventories matched a Git archive made directly from the tag. Each inventory had SHA-256 **4108d3d2c676be6d6856b5b879ed0aa4848c39aa4d9c107e85615253b9bb6cab**. To reproduce the digest, sort the relative paths, concatenate each lowercase SHA-256, two spaces, the path and a line feed, and hash the UTF-8 bytes. The digest detects changes relative to this edition.

## Authenticate the GitHub files

Use Bash with the GitHub CLI from the same directory. The separate Zenodo download is excluded from the GitHub verification.

~~~sh
set -eu
for name in dales-zelazko-teardown-v0.1.2-source.tar.gz dales-zelazko-teardown-v0.1.2-source.zip SHA256SUMS
do
  gh attestation verify "release-check/$name" --repo 0thernes/dales-zelazko-teardown --source-digest b960784de1697cbf4ebec21b9524abe8fa1b8a2c
done
~~~

On 20 December, all three subject checks passed for [release workflow run 48682413073](https://github.com/0thernes/dales-zelazko-teardown/actions/runs/48682413073/attempts/1). These attestations identify the build source and workflow. They do not establish the mathematical claims, independent replication, authorship of every input or peer review.

## Select the right identifier

| Reference | Scope |
|---|---|
| [10.5281/zenodo.25075025](https://doi.org/10.5281/zenodo.25075025) | Exact v0.1.2 software deposit |
| [10.5281/zenodo.25012387](https://doi.org/10.5281/zenodo.25012387) | Concept DOI spanning versions |
| [10.5281/zenodo.25012388](https://doi.org/10.5281/zenodo.25012388) | Earlier v0.1.1 software deposit |
| [Software Heritage snapshot](https://archive.softwareheritage.org/swh:1:snp:4adb5a02623ce749e4725c46c7cdd758fcfd54d0) | Earlier snapshot with main at v0.1.1, as recorded in the release metadata |

For revised documentation on the main branch, record the actual Git commit as well. The archived releases have their own immutable contents.
