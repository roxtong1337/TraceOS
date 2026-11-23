#!/usr/bin/env bash
set -euo pipefail
BASE=/home/sotong/TraceOS_Debug
ROOT="/tmp/traceos-rootfs-release-v11"
GUI="$BASE/gui"

unsquashfs -processors 2 -mem 128M -d "$ROOT" "$BASE/minimal-gui.squashfs" > "$GUI/unsquashfs-final.log"
python3 - "$ROOT" <<'PY'
import os
import sys
p=os.path.join(sys.argv[1], 'usr/bin/mtr-packet')
assert os.getxattr(p, 'security.capability'), 'file capability was lost'
PY
cp "$GUI/traceos-toolkit" "$ROOT/usr/local/bin/traceos-toolkit"
chmod 755 "$ROOT/usr/local/bin/traceos-toolkit"
chown 0:0 "$ROOT/usr/local/bin/traceos-toolkit"
XFWM_CONFIG="$ROOT/etc/xdg/xdg-xubuntu/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml"
if [ -f "$XFWM_CONFIG" ]; then
    sed -i '/name="use_compositing"/s/value="true"/value="false"/' "$XFWM_CONFIG"
fi
PLYMOUTH_DIR="$ROOT/usr/share/plymouth/themes/traceos"
mkdir -p "$PLYMOUTH_DIR"
cp -a "$GUI/plymouth-theme/traceos-final/." "$PLYMOUTH_DIR/"
chown -R 0:0 "$PLYMOUTH_DIR"
find "$PLYMOUTH_DIR" -type d -exec chmod 755 {} +
find "$PLYMOUTH_DIR" -type f -exec chmod 644 {} +
bash "$GUI/apply-traceos-ui.sh" "$ROOT"
ln -sfn /usr/share/plymouth/themes/traceos/traceos.plymouth \
    "$ROOT/etc/alternatives/default.plymouth"
cat > "$ROOT/usr/share/applications/traceos-evidence.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Evidence Triage
Comment=Digital evidence analysis and hashes
Exec=/usr/local/bin/traceos-toolkit --tool evidence
Icon=/usr/share/pixmaps/traceos/traceos-forensics.png
Terminal=false
Categories=Utility;X-TraceOS-Forensics;
EOF
chown 0:0 "$ROOT/usr/share/applications/traceos-evidence.desktop"
chmod 644 "$ROOT/usr/share/applications/traceos-evidence.desktop"

mksquashfs "$ROOT" "$BASE/minimal-final.squashfs" -noappend -comp gzip -b 131072 -processors 2 -mem 1G > "$GUI/mksquashfs-final.log"
