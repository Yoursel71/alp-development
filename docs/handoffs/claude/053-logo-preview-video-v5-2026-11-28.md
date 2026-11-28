Task / status:
Owner feedback 2026-11-28 morning: promo video too glossy and slow, wanted the v4 showcase style; the Start button
logo was wrong (twice); the alpbahOS Solid theme preview looked like Windows. Done: video v5, original logo back
(D193), theme previews, update 2026.11.28.4. Also: the owner's PC froze under my render load and was force powered off.

Host, branch and commit:
Owner's R53 PC, ~/alpbahOS/alpbahOS, main on `yoursel` (this commit).

Changed files:
- branding/icons/build_app_icon.py + hicolor/pixmaps PNG/SVG: the original alpbahOS-mark.svg on a square canvas (LOGO-ICON-03)
- profiles/welcome/app/Main.qml, mark.png (original mark); Welcome rebuilt for the update
- profiles/desktop/lookandfeel/org.alpbahos.solid.desktop/contents/previews/ (preview.png 600x337, fullscreenpreview.jpg)
- docs: DECISIONS D193, BACKLOG (LOGO-ICON-03, THEME-PREVIEW-01, BOOT-LOCALFS-01, INSTALLER-LEGEND-01), CURRENT

Behaviour (what works now):
- Update 2026.11.28.4 (sequence 16) published on system-updates-v1; u12.tar.gz removed (no longer listed).
- Owner's PC at 2026.11.28.4; Start button shows the original mark (checked by screenshot after a plasmashell restart).
- A white Start icon (alpbahos-start) was tried live and removed again the same hour (owner: "bu logoyu hiç kullanma").

Checks run and results:
- Update: R52 overlay install + second run "Sistem güncel: 2026.11.28.4"; live-root overlay with only u15.tar.gz -> installed.
- audit-isa.sh on stage-u15: alpbah-hosgeldin x86-64 baseline, 0 hits.
- tests/test_welcome_apply.py: 11 passed (before the start-icon change was reverted; the file is back to HEAD).
- Theme card in System Settings: not looked at.

Logs / screenshots / artifacts:
- Video v5: /mnt/hdd/video-tanitim/v5/ (kurgu.py renderer, audio.py from the v4 source, kurulum.json), ~/Videolar/alpbahOS-tanitim-v5.mp4
- New recordings: /mnt/hdd/video-tanitim/kayit/s0-acilis (GRUB->boot), s6-kurulum (installer pages), s6b-kurulum (copy
  progress, cut short by the freeze; times.json rebuilt at 2 fps)
- Update build: ~/alpbahos-r53/stage-u15, ~/alpbahos-r53/u15/

Known issues and open decisions:
- BOOT-LOCALFS-01: local-fs.target never starts at boot (two boots); nofail fstab mounts and the /tmp tmpfs line are not
  mounted. Owner PC workaround /etc/systemd/system/multi-user.target.d/alpbahos-diskler.conf. Root cause not found.
- Freeze cause: 12 render workers + 12 x264 + 6 GB QEMU + Steam/Discord on 23 GB RAM. Rule now: max 4 workers in
  MemoryMax scopes, no VM on top of a wide render.
- QEMU usb-tablet: the guest xHCI died ("HC died") during 20 fps screendump recording; virtio-tablet-pci works.
- INSTALLER-LEGEND-01: partition legend text unreadable in the dark theme.
- Owner PC zapret switch (from 052) still open.

Later the same day (BOOT-LOCALFS-01 fixed, update 2026.11.28.5, ISO r53e):
- Cause: /etc/systemd/system/tmp.mount masked (LFS book) + Calamares writes `tmpfs /tmp` for an SSD root -> local-fs.target
  Requires= a masked unit and is never started. Fix: profiles/disks/ one-time repair service; Calamares fstab.conf tmpOptions off.
- r53e: ~/alpbahos-r53/iso-yenile-r53e.log; fresh install in QEMU: fstab without /tmp, local-fs.target active.
- IA upload: ~/alpbahos-r53/ia-r53e-iso.log (item alpbahos-beta-0.9-r53e).

- r53e published: IA md5 fa0aa539ebb3713ec4a0bbc6ff9fb116 = local; GitHub pre-release beta-0.9-r53e-20261128; README/site links -> r53e.

Next single action:
Real-hardware install from r53e (owner); owner PC reboot to confirm BOOT-LOCALFS-01 without the old drop-in.
