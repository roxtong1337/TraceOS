# TraceOS 1.0 working draft — 11 November 2026

The current working image is `TraceOS-1.0-amd64-rc2.iso`. Its SHA-256 is in
`TraceOS-1.0-amd64-rc2.iso.sha256`. Keep this image for the upcoming TraceOS
interface revisions; it has not been designated for public release.

The boot menu now says TraceOS on both BIOS and UEFI. The Plymouth splash uses
its fingerprint evidence logo on a plain dark background. The BIOS path was
booted to the live XFCE desktop in a 1.5 GB VirtualBox VM. The UEFI GRUB menu
was checked visually; a full UEFI live boot and an installer run of RC2 have
not yet been performed.

The ISO's GRUB configuration, initrd, and minimal squashfs were extracted and
their MD5 hashes matched `md5sum.txt`. The superseded GUI, rescue, and RC1 ISO
copies plus obsolete squashfs layers were removed from D, freeing 23.27 GiB.
The working project and RC2 image remain on D.

# TraceOS 1.0 graphical forensics update

The new image is `TraceOS-1.0-amd64-gui.iso`. It retains the installer fix
below and adds a native GTK 3 desktop application with a menu bar, toolbar,
evidence tree, results and tasks tabs, and a process log. The old launchers
for Autopsy, The Sleuth Kit, TestDisk, PhotoRec, Foremost, ExifTool, Binwalk,
and Evidence Triage now open this application without an extra terminal.
Wireshark keeps its own graphical interface.

The application runs ExifTool, Binwalk, mmls, fls, and Foremost on a selected
file. It saves text reports to a case folder. Autopsy 2.24 opens in the local
browser; its Perl taint-mode PATH error was fixed in `/usr/bin/autopsy`.
TestDisk and PhotoRec use their native interactive terminal interfaces for
the recovery workflow.

The same changes were written to the minimal squashfs layer used by the
installed OS and to the standard live layer. Both squashfs layers were
rebuilt with fakeroot to preserve ownership, device nodes, and xattrs.
The ISO's BIOS and UEFI boot entries were replayed from the previously
tested installer-fixed image. `md5sum.txt` was updated for both layers.

Verification: The final ISO was booted to its live XFCE desktop in the
TraceOS-Test VM. The toolkit was launched directly from that ISO and its
appearance was captured in `traceos-gui-final-verified.png`. Seven forensic launchers
were confirmed to open without terminals. Autopsy returned HTTP 200 at
`http://127.0.0.1:9999/autopsy` in the VM. A GUI workflow test ran
ExifTool, found a Linux partition at sector 2048 with mmls, and listed a
file in that filesystem with fls. The currently mounted installer target
partition was also patched directly; see `traceos-target-patch.txt`.

The ISO's boot catalog and `.disk/info` were checked after rebuilding. Its
SHA-256 is recorded in `TraceOS-1.0-amd64-gui.iso.sha256`.

The TraceOS-Test VM initially showed a black screen for two reasons. Its
installed disk was missing the BIOS GRUB bootloader, and VirtualBox's VMSVGA
device triggered an `vmwgfx` unsupported-hypervisor error during live boot.
GRUB was installed to `/dev/sda`; the VM now boots from its virtual disk to
the TraceOS login screen. Its graphics controller is VBoxVGA with 128 MB of
video memory and 3D acceleration disabled. The final ISO also booted with
that setting. Live startup can take about two to three minutes while media
and initial services are processed.

# TraceOS 1.0 installer fix

The current tested deliverable is `TraceOS-1.0-amd64-installer-fixed.iso`.
The Xubuntu installer now opens to the language selection page when booted
from this ISO in the TraceOS-Test VirtualBox VM.

Cause: Cubic wrote `.disk/info` as `TraceOS 1.0 - Digital Forensics
(20261031)`, without a quoted release name. The Ubuntu Desktop Bootstrap
`ProductService` reads text before the first quotation mark and raised a
RangeError when no quotation mark existed. This led directly to the
"Something went wrong" page before language selection.

Fix: `.disk/info` now reads `TraceOS 1.0 "Digital Forensics" - Release amd64
(20261031)`. The matching entry in `md5sum.txt` was updated. All other ISO
contents and the BIOS/UEFI boot configuration were copied from
`TraceOS-1.0-amd64-cyber.iso`.

Verification: confirmed the corrected `.disk/info` and checksum entry inside
the ISO, checked the El Torito BIOS and UEFI boot entries, and booted the new
ISO in VirtualBox. Ubuntu Desktop Bootstrap reached "Choose your language".

## Prior cyber wallpaper revision

The current tested deliverable is `TraceOS-1.0-amd64-cyber.iso`. It retains the tool and icon refinements from the previous build and replaces only the default XFCE wallpaper. The ISO was rebuilt with its BIOS and UEFI boot setup and an updated `md5sum.txt`.

Changes:

- Replaced the default XFCE wallpaper with `assets/traceos-cyber-forensics.png`: a cyan fingerprint scan and distinct cyber forensic composition. The title reads `TraceOS` with `VERSION 1.0` below it.
- Added custom scalable icons and descriptions for the forensics launchers.
- Restored the official Wireshark icon, kept one visible Wireshark entry, and added it to the TraceOS toolkit menu.
- Added Evidence Triage, a read-only GUI workflow for file type, SHA-256, SHA-512, MD5, and ExifTool metadata.

Verification: the cyber ISO booted to the XFCE desktop in VirtualBox, where its wallpaper and title placement were checked at 1280×800. The prior build's Wireshark icon, Autopsy icon, toolkit category icon, and Evidence Triage report were tested in the live session; those files were carried over without changes.

The wallpaper background was generated with the built-in image generation tool using `assets/wallpaper-cyber-prompt.txt`. The exact text and typography were added with `assets/render_cyber_wallpaper.sh`. The wallpaper is static. The original Cubic project inside the builder VM was not changed; its next export would need these refinements reapplied. The tool and icon customization script is `../TraceOS_Work/customize_live.py`.

Space cleanup: the obsolete pre-fix and superseded refined ISOs and temporary extracted squashfs files were removed. `TraceOS-1.0-amd64-fixed.iso` was retained as a backup. Personal files and videos were untouched.

## Pending UI revision: green pixel hands and cyber terminal

Added `assets/traceos-pixel-hands-wallpaper.png`, based on the supplied green/cyan pixel-hand reference, with `TraceOS` lettering below the left hand. A copy is stored in `TraceOS_Work/TraceOS_Debug/gui/assets/` as the build input.

Added `TraceOS_Work/TraceOS_Debug/gui/apply-traceos-ui.sh` and wired it into both root filesystem layer build scripts. On the next layer rebuild it will install the wallpaper at `/usr/share/xfce4/backdrops/traceos.png`, update the Xubuntu XFCE wallpaper path, set XFCE Terminal to bright green text on near-black with a green/cyan palette, and give new Bash users a green prompt. The same configuration is applied to the live and installed system layers.

This is a UI source revision only. No squashfs layer or ISO has been rebuilt; the existing RC2 remains the previous draft pending further UI revisions.

## UI preview revision 8 (2026-11-11)

The latest preview will be `TraceOS-1.0-amd64-ui-preview8.iso`. It is a temporary VirtualBox preview build; RC2 remains untouched and this is not the final/public ISO.

- Set the desktop wallpaper to the supplied binary-cat reference image itself, centered on the XFCE desktop.
- Put the supplied binary-cat image under a green `TraceOS` title on the Plymouth splash and in the safe-graphics fallback logo.
- Removed the WhiteSur/macOS-style window buttons and bottom dock. Restored Xubuntu's Greybird-dark theme, standard right-side window controls, elementary-xfce icons, and single top panel.
- Kept the requested terminal hands background with green prompt/text and the custom forensics application icons.
- Repacked the live initrd with the updated Plymouth assets and set its default splash theme to TraceOS. The safe-graphics fallback logo and initrd release label are also TraceOS now.

The main and live filesystem layers are being rebuilt with root privileges so device nodes and capabilities remain intact. Preview7 exposed that the main root layer still had the old Xubuntu fallback logo, so this rebuild updates that copy too. RC2 remains untouched.
