#!/usr/bin/env python3
"""Apply TraceOS desktop refinements to the extracted live squashfs layer."""

from pathlib import Path
from shutil import copy2
import os
import subprocess


ROOT = Path('/home/sotong/TraceOS_Work/live-root')
ASSET = Path('/mnt/d/TraceOS_Output/assets/traceos-world-forensics.png')
BASE = Path('/mnt/d/TraceOS_Work/iso-parts/casper/minimal.squashfs')


def put(path: str, data: str, mode: int = 0o644) -> None:
    target = ROOT / path.lstrip('/')
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(data, encoding='utf-8')
    target.chmod(mode)


backdrop = ROOT / 'usr/share/xfce4/backdrops/traceos.png'
backdrop.parent.mkdir(parents=True, exist_ok=True)
copy2(ASSET, backdrop)
backdrop.chmod(0o644)

palette = {
    'autopsy': ('#16394b', '#6bd2dc', '<circle cx="35" cy="34" r="13"/><path d="m45 44 12 12M25 34h20M35 24v20"/>'),
    'binwalk': ('#18344d', '#71c6fb', '<rect x="20" y="21" width="36" height="34" rx="3"/><path d="M20 31h36M30 39h5M40 39h5M30 47h5M40 47h5"/>'),
    'exiftool': ('#24404a', '#a2e0bd', '<path d="M20 26h22l14 13-17 17-19-19z"/><circle cx="29" cy="34" r="3"/><path d="m39 44 7-7"/>'),
    'foremost': ('#48362e', '#ffbf87', '<path d="M25 18h20l8 8v31H25zM45 18v9h8M30 35h18M30 42h18M30 49h12"/>'),
    'photorec': ('#26423c', '#a4e3b3', '<rect x="18" y="22" width="40" height="34" rx="3"/><circle cx="47" cy="32" r="4"/><path d="m22 51 12-12 8 8 5-5 8 9"/>'),
    'sleuthkit': ('#253b52', '#9dc8ff', '<path d="M20 22h25l10 10v23H20zM45 22v10h10"/><circle cx="36" cy="41" r="7"/><path d="m41 46 7 7"/>'),
    'testdisk': ('#3b354e', '#c5b6ff', '<rect x="18" y="23" width="40" height="32" rx="5"/><path d="M24 30h28M25 47h23"/><circle cx="51" cy="47" r="2"/>'),
    'forensics': ('#173d48', '#79d8df', '<circle cx="36" cy="36" r="18"/><circle cx="36" cy="36" r="9"/><path d="M36 12v10M36 50v10M12 36h10M50 36h10"/>'),
    'evidence': ('#354037', '#d1e6a5', '<path d="M23 17h25l8 8v32H23zM48 17v9h8M29 36h20M29 44h20"/><circle cx="39" cy="51" r="3"/>'),
}

for name, (bg, stroke, motif) in palette.items():
    svg = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 72 72">
<defs><linearGradient id="g" x2="1" y2="1"><stop stop-color="{bg}"/><stop offset="1" stop-color="#101c2a"/></linearGradient></defs>
<rect x="4" y="4" width="64" height="64" rx="16" fill="url(#g)" stroke="{stroke}" stroke-opacity=".45"/>
<g fill="none" stroke="{stroke}" stroke-width="2.7" stroke-linecap="round" stroke-linejoin="round">{motif}</g>
</svg>'''
    put(f'usr/share/icons/hicolor/scalable/apps/traceos-{name}.svg', svg)

for size in (16, 24, 32, 48, 64, 128, 256):
    icon_path = f'usr/share/icons/hicolor/{size}x{size}/apps/org.wireshark.Wireshark.png'
    target = ROOT / icon_path
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(subprocess.check_output(['unsquashfs', '-cat', str(BASE), icon_path]))
    target.chmod(0o644)

apps = [
    ('autopsy', 'Autopsy', 'Analisis disk dan sistem berkas melalui antarmuka web lokal', '/usr/local/bin/traceos-launch autopsy', True),
    ('sleuthkit', 'The Sleuth Kit', 'Investigasi sistem berkas dan disk image', '/usr/local/bin/traceos-launch fls', True),
    ('testdisk', 'TestDisk', 'Analisis dan pemulihan partisi', '/usr/local/bin/traceos-launch testdisk', True),
    ('photorec', 'PhotoRec', 'Pemulihan file berdasarkan signature', '/usr/local/bin/traceos-launch photorec', True),
    ('foremost', 'Foremost', 'File carving dari disk image', '/usr/local/bin/traceos-launch foremost', True),
    ('exiftool', 'ExifTool', 'Pemeriksaan metadata berkas', '/usr/local/bin/traceos-launch exiftool', True),
    ('binwalk', 'Binwalk', 'Analisis struktur berkas biner', '/usr/local/bin/traceos-launch binwalk', True),
    ('wireshark', 'Wireshark', 'Analisis paket dan berkas PCAP', 'wireshark %f', False),
    ('evidence', 'Evidence Triage', 'Hash, tipe file, dan metadata tanpa mengubah barang bukti', '/usr/local/bin/traceos-evidence-triage', False),
]

for slug, name, comment, command, terminal in apps:
    icon = 'org.wireshark.Wireshark' if slug == 'wireshark' else f'traceos-{slug}'
    put(f'usr/share/applications/traceos-{slug}.desktop', f'''[Desktop Entry]
Type=Application
Version=1.0
Name={name}
Comment={comment}
Exec={command}
Icon={icon}
Terminal={'true' if terminal else 'false'}
Categories=Utility;X-TraceOS-Forensics;
StartupNotify={'false' if terminal else 'true'}
{'Hidden=true' if slug == 'wireshark' else ''}
''')

native_path = 'usr/share/applications/org.wireshark.Wireshark.desktop'
native = subprocess.check_output(['unsquashfs', '-cat', str(BASE), native_path], text=True)
assert 'Categories=Network;Monitor;Qt;' in native
native = native.replace('Categories=Network;Monitor;Qt;', 'Categories=Network;Monitor;Qt;X-TraceOS-Forensics;')
put(native_path, native)

put('usr/share/desktop-directories/traceos-forensics.directory', '''[Desktop Entry]
Type=Directory
Name=TraceOS Forensics Toolkit
Comment=Digital Forensics and Evidence Analysis
Icon=traceos-forensics
''')

put('usr/local/bin/traceos-evidence-triage', '''#!/usr/bin/env bash
set -euo pipefail

target=$(zenity --file-selection --title="TraceOS — Pilih berkas bukti") || exit 0
report=$(mktemp)
trap 'rm -f -- "$report"' EXIT
{
  printf 'TRACEOS — EVIDENCE TRIAGE\\n'
  printf 'Berkas: %s\\n\\n' "$target"
  printf 'Tipe: '
  file -b -- "$target"
  printf '\\nSHA-256: '
  sha256sum -- "$target" | cut -d' ' -f1
  printf 'SHA-512: '
  sha512sum -- "$target" | cut -d' ' -f1
  printf 'MD5 (pembanding): '
  md5sum -- "$target" | cut -d' ' -f1
  printf '\\nMETADATA\\n'
  exiftool -- "$target" || true
} > "$report"
zenity --text-info --title="TraceOS — Laporan bukti" --filename="$report" --width=850 --height=650
''', 0o755)

subprocess.run(['gtk-update-icon-cache', '-f', '-t', str(ROOT / 'usr/share/icons/hicolor')], check=True)

print('TraceOS live layer customized:', backdrop)
