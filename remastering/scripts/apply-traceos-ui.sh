#!/usr/bin/env bash
set -euo pipefail

ROOT=${1:?Usage: apply-traceos-ui.sh ROOTFS}
BASE=/home/sotong/TraceOS_Debug
GUI="$BASE/gui"

BACKDROP="$ROOT/usr/share/xfce4/backdrops"
mkdir -p "$BACKDROP"
install -m 0644 "$GUI/assets/traceos-binary-cat-wallpaper.png" "$BACKDROP/traceos.png"

DESKTOP_XML="$ROOT/etc/xdg/xdg-xubuntu/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml"
if [ -f "$DESKTOP_XML" ]; then
    sed -i '/name="image-path"/s|value="[^"]*"|value="/usr/share/xfce4/backdrops/traceos.png"|' "$DESKTOP_XML"
    # Fill the display with the user's supplied wallpaper at every resolution.
    sed -i '/name="image-style"/s|value="[0-9]*"|value="3"|' "$DESKTOP_XML"
    sed -i '/name="show-home"/s|value="true"|value="false"|' "$DESKTOP_XML"
    sed -i '/name="show-trash"/s|value="true"|value="false"|' "$DESKTOP_XML"
fi

# User-provided application icons and the low-contrast terminal background.
TRACEOS_PIXMAPS="$ROOT/usr/share/pixmaps/traceos"
TRACEOS_ICON_PATH=/usr/share/pixmaps/traceos
mkdir -p "$TRACEOS_PIXMAPS"
tar -xzf "$GUI/assets/traceos-user-icons.tar.gz" -C "$TRACEOS_PIXMAPS"
install -m 0644 "$TRACEOS_PIXMAPS/terminal-hands.jpg" "$BACKDROP/traceos-terminal-hands.jpg"

# The initramfs and early userspace may fall back to Xubuntu's logo theme in
# safe-graphics mode. Use the supplied boot composite there too, with the same
# plain image-only script as the TraceOS theme.
FALLBACK_PLYMOUTH="$ROOT/usr/share/plymouth/themes/xubuntu-logo"
if [ -d "$FALLBACK_PLYMOUTH" ]; then
    install -m 0644 "$GUI/assets/traceos-binary-cat-splash.png" "$FALLBACK_PLYMOUTH/logo.png"
    install -m 0644 "$GUI/assets/traceos-binary-cat-splash-16bit.png" "$FALLBACK_PLYMOUTH/logo_16bit.png"
    install -m 0644 "$GUI/plymouth-theme/traceos-final/wallpaper.png" "$FALLBACK_PLYMOUTH/wallpaper.png"
    install -m 0644 "$GUI/plymouth-theme/traceos-final/traceos.script" "$FALLBACK_PLYMOUTH/xubuntu-logo.script"
fi

OS_RELEASE="$ROOT/usr/lib/os-release"
if [ -f "$OS_RELEASE" ]; then
    sed -i \
        -e 's/^NAME=.*/NAME="TraceOS"/' \
        -e 's/^PRETTY_NAME=.*/PRETTY_NAME="TraceOS 1.0 - Digital Forensics"/' \
        "$OS_RELEASE"
fi
LSB_RELEASE="$ROOT/etc/lsb-release"
if [ -f "$LSB_RELEASE" ]; then
    sed -i \
        -e 's/^DISTRIB_ID=.*/DISTRIB_ID=TraceOS/' \
        -e 's/^DISTRIB_DESCRIPTION=.*/DISTRIB_DESCRIPTION="TraceOS 1.0 - Digital Forensics"/' \
        "$LSB_RELEASE"
fi

for APP_ICON in autopsy binwalk exiftool photorec foremost testdisk sleuthkit; do
    DESKTOP="$ROOT/usr/share/applications/traceos-${APP_ICON}.desktop"
    if [ -f "$DESKTOP" ]; then
        sed -i "s|^Icon=.*|Icon=$TRACEOS_ICON_PATH/${APP_ICON}.png|" "$DESKTOP"
    fi
done
for DESKTOP in "$ROOT/usr/share/applications/traceos-toolkit.desktop" "$ROOT/usr/share/applications/traceos-evidence.desktop"; do
    if [ -f "$DESKTOP" ]; then
        sed -i "s|^Icon=.*|Icon=$TRACEOS_ICON_PATH/traceos-forensics.png|" "$DESKTOP"
    fi
done

# Keep the standard Xubuntu XFCE look; use the desktop's own Greybird theme
# and elementary-xfce icons instead of the WhiteSur/macOS-style treatment.
XFCONF_DIR="$ROOT/etc/xdg/xdg-xubuntu/xfce4/xfconf/xfce-perchannel-xml"
XSETTINGS_CONFIG="$XFCONF_DIR/xsettings.xml"
if [ -f "$XSETTINGS_CONFIG" ]; then
    sed -i '/name="ThemeName"/s|value="[^"]*"|value="Greybird-dark"|' "$XSETTINGS_CONFIG"
    sed -i '/name="IconThemeName"/s|value="[^"]*"|value="elementary-xfce-dark"|' "$XSETTINGS_CONFIG"
    sed -i '/name="DecorationLayout"/s|value="[^"]*"|value="menu:minimize,maximize,close"|' "$XSETTINGS_CONFIG"
fi
if [ -f "$XFCONF_DIR/xfwm4.xml" ]; then
    sed -i '/name="theme"/s|value="[^"]*"|value="Greybird-dark"|' "$XFCONF_DIR/xfwm4.xml"
    sed -i '/name="button_layout"/s#value="[^"]*"#value="O|HMC"#' "$XFCONF_DIR/xfwm4.xml"
fi

# Restore Xubuntu's single standard top panel. The pinned application dock was
# part of the previous macOS-style mockup and is intentionally removed.
PANEL_DEFAULT="$ROOT/etc/xdg/xdg-xubuntu/xfce4/panel/default.xml"
mkdir -p "$(dirname "$PANEL_DEFAULT")"
install -m 0644 "$GUI/config/xfce-panel/default.xml" "$PANEL_DEFAULT"

TERMINAL_CONFIG="$GUI/config/xfce-terminal/terminalrc"
SYSTEM_TERMINAL="$ROOT/etc/xdg/xdg-xubuntu/xfce4/terminal/terminalrc"
mkdir -p "$(dirname "$SYSTEM_TERMINAL")" "$ROOT/etc/skel/.config/xfce4/terminal"
install -m 0644 "$TERMINAL_CONFIG" "$SYSTEM_TERMINAL"
install -m 0644 "$TERMINAL_CONFIG" "$ROOT/etc/skel/.config/xfce4/terminal/terminalrc"

SKEL_BASHRC="$ROOT/etc/skel/.bashrc"
if [ -f "$SKEL_BASHRC" ] && ! grep -q 'TRACEOS_CYBER_PROMPT' "$SKEL_BASHRC"; then
    cat >> "$SKEL_BASHRC" <<'EOF'

# TRACEOS_CYBER_PROMPT: green prompt for TraceOS forensic sessions.
case $- in
    *i*) PS1='\[\e[1;32m\]┌─[\u@\h]─[\w]\n└─$ \[\e[0m\]' ;;
esac
EOF
fi
