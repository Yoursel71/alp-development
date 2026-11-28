Task / status:
Owner's 20-question round (2026-11-27, D189-D192) shipped as signed updates 2026.11.27.3 → 2026.11.28.3; ISO r53d respun
and published on the Internet Archive; promo video in progress (render running overnight). Partial: SMB, flatpak+libXau,
alp recipes for the overlay tools (needs a real catalog key), Plymouth/GRUB logo (next ISO).

Host, branch and commit:
Owner's R53 PC (alpbahOS itself), checkout ~/alpbahOS/alpbahOS, main on `yoursel`, last commit f503dc6 (+ this note).

Changed files (main ones):
- docs/handoffs/ai/alp-prototype/alp.py (+ tests/test_app_notes.py, tests/test_upgrade_all.py, backend --no-flathub)
- profiles/updates/system-update.py (now in the repo; delta: skips archives whose paths are installed)
- scripts/updates/make-update.py (carried files in <name>-tasinan.tar.gz, per-artifact `paths`)
- scripts/updates/iso-yenile.sh (ISO respin)
- profiles/windows-apps/ (exe-ac, kiorc, NTFS rules + notifier), profiles/games/ (oyun-modu), profiles/tools/,
  profiles/zapret/, profiles/welcome/ (7-step Welcome), profiles/apps/apps.json, profiles/desktop/xdg/spectaclerc
- branding/icons/build_app_icon.py + hicolor/pixmaps (new app icon)
- docs: DECISIONS (D189-D192), BACKLOG rows, CURRENT, README, site/docs

Behaviour (what works now):
See CURRENT.md top bullet. Owner's PC is at 2026.11.28.3. The owner's own /opt/zapret keeps running; the shipped
alpbahos-zapret.service stays off there on purpose (ConditionPathExists) until the owner wants the switch.

Checks run and results:
- alp suite: 496 passed, 18 skipped (host python, owner's PC).
- Every update: R52 overlay (r4-root + stage-r52) install + second run "Sistem güncel"; live-root overlay with only the
  new archive present (delta path) → installed.
- zapret end-to-end limited to uid nobody: direct 000, through new tpws 200 (discord.com, roblox.com).
- NTFS hibernation: loop images (HIBR hiberfil) → ro + notice; clean → rw.
- r53d: QEMU UEFI live boot to the desktop; IA md5 = local md5 (2433862819a81a86b6a1c42a2228a496). Install from r53d: not run.
- Welcome pages rendered offscreen and clicked through in the r53d VM (recording).

Logs / screenshots / artifacts:
- ~/alpbahos-r53/u9 … u14 (update builds), ~/alpbahos-r53/iso-yenile-r53d.log, /mnt/hdd/alpbahOS-iso/ (r53c, r53d, wallpapers zip)
- Video work: /mnt/hdd/video-tanitim/ (vm/vmctl.py QMP driver with Turkish-Q typing, vm/sahne.py scenes, kayit/ raw frames,
  hazirla.py cursor overlay, sahneler/ clips, muzik.py procedural music, sahne3d.py Blender 5.3 scene, render/ frames)
- Blender 5.3.0 (sha256 checked) in /mnt/hdd/araclar/

Known issues and open decisions:
- Owner's PC: switch from /opt/zapret to alpbahos-zapret? (owner decides; brief Discord reconnect)
- KIO asked "Bu dosyayı başlatmak ister misiniz?" before the exe helper; fixed by /etc/xdg/kiorc behaviourOnLaunch=open (2026.11.28.2).
- Live session doctor: disk check skipped there; drkonqi-coredump-pickup ignored.

Next single action:
When the render finishes: encode frames + muzik.wav into the final MP4, review, deliver to the owner.
