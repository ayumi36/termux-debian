#!/data/data/com.termux/files/usr/bin/bash
set -u

OUT="${1:-$PWD/package-state}"
mkdir -p "$OUT"

echo "Collecting Termux state into: $OUT"

if command -v termux-info >/dev/null 2>&1; then
    termux-info > "$OUT/termux-info.txt" 2>&1 || true
fi

dpkg-query -W -f='${binary:Package}\t${Version}\n' \
    > "$OUT/termux-packages.tsv" 2>/dev/null || true

apt-mark showhold > "$OUT/termux-held-packages.txt" 2>/dev/null || true
apt-cache policy firefox > "$OUT/firefox-policy.txt" 2>/dev/null || true
firefox --version > "$OUT/firefox-version.txt" 2>&1 || true
proot-distro list > "$OUT/proot-distro-list.txt" 2>&1 || true

if command -v proot-distro >/dev/null 2>&1; then
    proot-distro login debian --user akirou -- bash -lc '
        dpkg-query -W -f='"'"'${binary:Package}\t${Version}\n'"'"'
    ' > "$OUT/debian-packages.tsv" 2>/dev/null || true

    proot-distro login debian --user akirou -- bash -lc '
        printf "Debian: "; cat /etc/debian_version 2>/dev/null || true
        printf "Architecture: "; dpkg --print-architecture 2>/dev/null || true
        printf "chatgpt path: "; command -v chatgpt 2>/dev/null || true
        dpkg -l | grep -Ei "chatgpt|codex" || true
    ' > "$OUT/debian-summary.txt" 2>&1 || true
fi

echo "Done."
echo "Send the package-state folder back if you want a true version-locked dependency manifest."
