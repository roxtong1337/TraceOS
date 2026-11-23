#!/usr/bin/env bash
set -euo pipefail
BASE=/home/sotong/TraceOS_Debug
GUI="$BASE/gui"
ROOT="/tmp/traceos-live-rootfs-preview-v3"

python3 - "$ROOT" <<'PY'
from pathlib import Path
import shutil
import sys
p = Path(sys.argv[1])
assert p == Path('/tmp/traceos-live-rootfs-preview-v3')
shutil.rmtree(p, ignore_errors=True)
PY

unsquashfs -processors 2 -mem 128M -d "$ROOT" "$BASE/minimal.standard.live.squashfs" > "$GUI/unsquashfs-live.log"
python3 - <<'PY'
import os
p='/tmp/traceos-live-rootfs-preview-v3/usr/share/applications'
assert os.getxattr(p, 'trusted.overlay.origin'), 'overlay metadata was lost'
PY

for desktop in "$GUI"/live-source/usr/share/applications/traceos-*.desktop; do
    cp "$desktop" "$ROOT/usr/share/applications/"
done
cp "$GUI/traceos-toolkit" "$ROOT/usr/local/bin/traceos-toolkit"
chmod 755 "$ROOT/usr/local/bin/traceos-toolkit"
chown 0:0 "$ROOT/usr/local/bin/traceos-toolkit"
bash "$GUI/apply-traceos-ui.sh" "$ROOT"

mksquashfs "$ROOT" "$BASE/minimal.standard.live-gui.squashfs" -noappend -comp gzip -b 131072 -processors 2 -mem 1G > "$GUI/mksquashfs-live.log"
