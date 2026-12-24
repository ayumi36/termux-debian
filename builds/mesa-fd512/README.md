# Mesa FD512 / KGSL / legacy ION build

Known working Debian branch:
- repo: `ayumi36/mesa-for-android-container`
- branch: `fd512-legacy-ion`
- head: `c4cc2df975a44ffd249cfd0c1f937f4acc18e132`

The branch verifies that the KGSL code contains:
- `ION_IOC_SHARE`
- the runtime path marker `dma-buf allocator: legacy ION`

A successful Debian 13 ARM64 GitHub Actions run produced the artifact included
under `_release-assets/mesa/`.

The actual artifact filename reports:
`26.1.0-devel-20260906_fd512_legacy_ion_debian_trixie_arm64`

Historical device notes referenced a later/different Mesa 26.2.0-devel source
state. This pack intentionally does not silently merge those two version claims.
Use the included artifact name + branch SHA as the reproducible CI record.

The separate branch `termux-fd512-legacy-ion` is experimental and is NOT marked
as the stable desktop path.
