#!/usr/bin/env bash
set -euo pipefail
ROOT=/tmp/traceos-clean-rootfs
BASE=/home/sotong/TraceOS_Debug
GUI="$BASE/gui"

echo "=== [1/7] Protecting Forensics, Browser, XFCE Desktop & Theme packages ==="
PROTECT_EXACT=(
  autopsy sleuthkit testdisk foremost binwalk python3-binwalk libimage-exiftool-perl
  wireshark wireshark-common libwireshark17t64 libwireshark-data tcpdump gdb
  libsqlite3-0 libewf2 libafflib0t64 p7zip-full squashfs-tools mtr-tiny
  firefox snapd
  xfwm4 xfce4-panel xfce4-session xfce4-settings xfce4-terminal xfce4-appfinder
  xfce4-notifyd xfce4-power-manager xfce4-screenshooter xfce4-taskmanager
  xfce4-whiskermenu-plugin xfce4-pulseaudio-plugin xfce4-indicator-plugin
  xfce4-statusnotifier-plugin xfdesktop4 thunar thunar-archive-plugin thunar-volman
  lightdm lightdm-gtk-greeter greybird-gtk-theme elementary-xfce-icon-theme
  xubuntu-artwork xubuntu-default-settings xubuntu-icon-theme
  plymouth plymouth-theme-xubuntu-logo
  mousepad engrampa ristretto network-manager network-manager-gnome
  python3-gi gir1.2-gtk-3.0 zenity curl wget openssh-client sudo locales
  grub-common os-prober cloud-init atril
)

# Also collect all installed xfce/xorg/pipewire/pulseaudio/plymouth/theme packages
mapfile -t PROTECT_GLOB < <(chroot "$ROOT" dpkg-query -W -f='${Package}\n' 2>/dev/null | grep -E '^(xfce4-|libxfce4|xserver-xorg|pipewire|wireplumber|pulseaudio|plymouth|greybird|elementary-xfce|lightdm|thunar|xubuntu-artwork|xubuntu-default-settings|xubuntu-icon-theme|network-manager|libqt6)' || true)

PROTECT_ALL=()
for p in "${PROTECT_EXACT[@]}" "${PROTECT_GLOB[@]}"; do
  if chroot "$ROOT" dpkg-query -W -f='${Status}\n' "$p" 2>/dev/null | grep -q "install ok installed"; then
    PROTECT_ALL+=("$p")
  fi
done
echo "Marking ${#PROTECT_ALL[@]} core/forensics/theme packages as manual..."
chroot "$ROOT" apt-mark manual "${PROTECT_ALL[@]}" >/dev/null

echo "=== [2/7] Purging heavy non-forensics packages ==="
PURGE_EXACT=(
  libreoffice-core libreoffice-common libreoffice-writer libreoffice-calc
  libreoffice-impress libreoffice-draw libreoffice-math libreoffice-gnome
  libreoffice-gtk3 libreoffice-style-yaru libreoffice-style-colibre
  libreoffice-style-elementary libreoffice-base-core fonts-opensymbol hunspell-en-us
  mythes-en-us hyphen-en-us
  gimp gimp-data
  thunderbird
  xubuntu-docs xubuntu-community-wallpapers xubuntu-community-wallpapers-jammy
  xubuntu-community-wallpapers-noble
  pocketsphinx-en-us speech-dispatcher libflite1 onboard onboard-data brltty orca
  fonts-noto-cjk
  gnome-mines gnome-sudoku sgt-puzzles sgt-launcher
  rhythmbox parole hexchat pidgin transmission-gtk transmission-common simple-scan xfburn
  cups cups-daemon cups-browsed cups-bsd cups-client cups-filters cups-core-drivers
  hplip foomatic-db-compressed-ppds
  python3-scipy python3-sympy python3-matplotlib libjs-mathjax
)
mapfile -t PRINTER_PKGS < <(chroot "$ROOT" dpkg-query -W -f='${Package}\n' 2>/dev/null | grep -E '^(printer-driver-|hplip|foomatic-|gutenprint|bluez-cups|system-config-printer)' || true)

PURGE_LIST=()
for p in "${PURGE_EXACT[@]}" "${PRINTER_PKGS[@]}"; do
  if chroot "$ROOT" dpkg-query -W -f='${Status}\n' "$p" 2>/dev/null | grep -q "install ok installed"; then
    PURGE_LIST+=("$p")
  fi
done
echo "Purging ${#PURGE_LIST[@]} packages..."

# Bind minimal /dev/null & /proc for dpkg triggers, prevent services from starting
cat > "$ROOT/usr/sbin/policy-rc.d" <<'EOF'
#!/bin/sh
exit 101
EOF
chmod +x "$ROOT/usr/sbin/policy-rc.d"
cleanup_mounts() {
  rm -f "$ROOT/usr/sbin/policy-rc.d"
  umount -lf "$ROOT/proc" 2>/dev/null || true
  umount -lf "$ROOT/sys" 2>/dev/null || true
  umount -lf "$ROOT/dev/pts" 2>/dev/null || true
  umount -lf "$ROOT/dev" 2>/dev/null || true
}
trap cleanup_mounts EXIT

mount --bind /dev "$ROOT/dev"
mount --bind /dev/pts "$ROOT/dev/pts"
mount --bind /proc "$ROOT/proc"
mount --bind /sys "$ROOT/sys"

# First verify 0 new packages will be installed
SIM_OUT=$(chroot "$ROOT" env DEBIAN_FRONTEND=noninteractive apt-get purge --simulate "${PURGE_LIST[@]}" 2>&1)
if echo "$SIM_OUT" | grep -q "The following NEW packages will be installed:"; then
  echo "ERROR: apt wants to install new packages during purge!"
  echo "$SIM_OUT" | tail -n 30
  exit 1
fi

chroot "$ROOT" env DEBIAN_FRONTEND=noninteractive apt-get purge -y "${PURGE_LIST[@]}"
echo "=== [3/7] Running apt-get autoremove --purge ==="
chroot "$ROOT" env DEBIAN_FRONTEND=noninteractive apt-get autoremove --purge -y

echo "=== [4/7] Removing unused snaps (thunderbird, snap-store, firmware-updater) while keeping Firefox ==="
python3 - "$ROOT" <<'PY'
import json, os, shutil, sys

root = sys.argv[1]
remove_snaps = {"thunderbird", "snap-store", "firmware-updater"}

# 1. Update seed.yaml
seed_yaml = os.path.join(root, "var/lib/snapd/seed/seed.yaml")
if os.path.exists(seed_yaml):
    with open(seed_yaml) as f:
        lines = f.readlines()
    out_lines = []
    block = []
    in_item = False
    def flush_block():
        if not block:
            return
        text = "".join(block)
        if not any(f"name: {s}\n" in text for s in remove_snaps):
            out_lines.extend(block)
    for line in lines:
        if line.startswith("- "):
            flush_block()
            block = [line]
            in_item = True
        elif in_item and (line.startswith(" ") or line.strip() == ""):
            block.append(line)
        else:
            flush_block()
            block = []
            in_item = False
            out_lines.append(line)
    flush_block()
    with open(seed_yaml, "w") as f:
        f.writelines(out_lines)
    print("Updated seed.yaml")

# 2. Update state.json
state_path = os.path.join(root, "var/lib/snapd/state.json")
if os.path.exists(state_path):
    with open(state_path) as f:
        st = json.load(f)
    snaps = st.get("data", {}).get("snaps", {})
    for s in list(snaps.keys()):
        if s in remove_snaps:
            del snaps[s]
            print(f"Removed {s} from state.json")
    # Also clean snap connections mentioning removed snaps
    conns = st.get("data", {}).get("conns", {})
    for k in list(conns.keys()):
        if any(k.startswith(f"{s}:") or f" {s}:" in k for s in remove_snaps):
            del conns[k]
    with open(state_path, "w") as f:
        json.dump(st, f)

# 3. Delete .snap files, desktop files, mount units, /snap/<name>
for subdir in ["var/lib/snapd/seed/snaps", "var/lib/snapd/snaps"]:
    d = os.path.join(root, subdir)
    if os.path.isdir(d):
        for fn in os.listdir(d):
            if any(fn.startswith(f"{s}_") for s in remove_snaps):
                p = os.path.join(d, fn)
                sz = os.path.getsize(p)
                os.remove(p)
                print(f"Deleted {subdir}/{fn} ({sz/1048576:.1f} MB)")

for s in remove_snaps:
    escaped = s.replace("-", r"\x2d")
    for unit_dir in ["etc/systemd/system", "etc/systemd/system/multi-user.target.wants"]:
        d = os.path.join(root, unit_dir)
        if os.path.isdir(d):
            for fn in os.listdir(d):
                if fn.startswith(f"snap-{escaped}-") or fn.startswith(f"snap-{s}-"):
                    os.remove(os.path.join(d, fn))
                    print(f"Deleted {unit_dir}/{fn}")
    snap_dir = os.path.join(root, "snap", s)
    if os.path.exists(snap_dir):
        shutil.rmtree(snap_dir, ignore_errors=True)
    # desktop entries in /var/lib/snapd/desktop/applications
    desk_dir = os.path.join(root, "var/lib/snapd/desktop/applications")
    if os.path.isdir(desk_dir):
        for fn in os.listdir(desk_dir):
            if fn.startswith(f"{s}_"):
                os.remove(os.path.join(desk_dir, fn))
PY

echo "=== [5/7] Fixing Installer Error (CDROM Offline Pin + Locale en_US.UTF-8) ==="
mkdir -p "$ROOT/etc/apt/preferences.d"
cat > "$ROOT/etc/apt/preferences.d/99-traceos-cdrom-local" <<'EOF'
# Prefer local /cdrom pool packages during Ubuntu/TraceOS installation so
# curtin installs the bundled kernel and firmware offline without timing out
# on slow online mirrors. Once /cdrom is removed after installation, normal
# online apt updates work without restriction.
Package: *
Pin: origin ""
Pin-Priority: 1001
EOF
chmod 644 "$ROOT/etc/apt/preferences.d/99-traceos-cdrom-local"

if [ -f "$ROOT/etc/locale.gen" ]; then
  sed -i 's/^# *en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' "$ROOT/etc/locale.gen"
fi
chroot "$ROOT" locale-gen en_US.UTF-8

echo "=== [6/7] Re-verifying TraceOS UI/Theme & Forensics Tools ==="
bash "$GUI/apply-traceos-ui.sh" "$ROOT"
XFWM_CONFIG="$ROOT/etc/xdg/xdg-xubuntu/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml"
if [ -f "$XFWM_CONFIG" ]; then
  sed -i '/name="use_compositing"/s/value="true"/value="false"/' "$XFWM_CONFIG"
fi

echo "--- Verifying Forensics Tools & Browser & Theme ---"
for cmd in autopsy mmls fls testdisk photorec foremost binwalk exiftool wireshark tcpdump; do
  if chroot "$ROOT" which "$cmd" >/dev/null 2>&1; then
    echo "  [OK] $cmd"
  else
    echo "  [MISSING!] $cmd"
    exit 1
  fi
done
test -x "$ROOT/usr/local/bin/traceos-toolkit" && echo "  [OK] traceos-toolkit"
test -f "$ROOT/usr/share/xfce4/backdrops/traceos.png" && echo "  [OK] traceos.png wallpaper"
test -f "$ROOT/usr/share/plymouth/themes/traceos/traceos.plymouth" && echo "  [OK] traceos plymouth theme"
test -f "$ROOT/var/lib/snapd/snaps/firefox_8863.snap" && echo "  [OK] firefox snap intact"
test -d "$ROOT/usr/share/themes/Greybird-dark" && echo "  [OK] Greybird-dark theme intact"
test -d "$ROOT/usr/share/icons/elementary-xfce-dark" && echo "  [OK] elementary-xfce-dark icons intact"

echo "=== [7/7] Cleaning APT caches and temporary files ==="
chroot "$ROOT" apt-get clean
rm -rf "$ROOT/var/lib/apt/lists/"* "$ROOT/tmp/"* "$ROOT/var/tmp/"*
cleanup_mounts
trap - EXIT

# Verify capability xattr still intact
python3 -c "import os; assert os.getxattr('$ROOT/usr/bin/mtr-packet', 'security.capability')" && echo "  [OK] security.capability xattr intact"

echo "=== FINAL ROOTFS SIZE ==="
du -sh "$ROOT"
echo "ALL CLEANUP AND FIXES COMPLETED SUCCESSFULLY!"
