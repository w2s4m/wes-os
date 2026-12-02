#!/bin/bash
# Build a WES OS update pack from the current ISO build tree and refresh version.json.
# Usage: ./make-update.sh <new-version> <notes>
# Then push version.json + packs/wes-update-<new-version>.tar.gz to the w2s4m/wes-os repo.
set -e
VER="${1:?usage: make-update.sh <version> <notes>}"
NOTES="${2:-WES OS $VER}"
ROOT=~/workspace/iso-build/rootfs
OUT=~/workspace/wes-os-updates
TMP=$(mktemp -d)
cp "$ROOT/opt/wesam-os/index.html" "$TMP/index.html"
cp -r "$ROOT/opt/wes-bridge/cgi-bin" "$TMP/cgi-bin"
printf '%s\n' "$VER" > "$TMP/version.txt"
cat > "$TMP/install.sh" <<'EOF'
#!/bin/sh
cp index.html /opt/wesam-os/index.html
cp cgi-bin/* /opt/wes-bridge/cgi-bin/ 2>/dev/null
chmod +x /opt/wes-bridge/cgi-bin/* 2>/dev/null
exit 0
EOF
mkdir -p "$OUT/packs"
tar -czf "$OUT/packs/wes-update-$VER.tar.gz" -C "$TMP" .
printf '{"version":"%s","notes":"%s","pack":"https://raw.githubusercontent.com/w2s4m/wes-os/main/packs/wes-update-%s.tar.gz"}' "$VER" "$NOTES" "$VER" > "$OUT/version.json"
rm -rf "$TMP"
echo "Built: $OUT/packs/wes-update-$VER.tar.gz"
echo "Manifest: $OUT/version.json -> $VER"
