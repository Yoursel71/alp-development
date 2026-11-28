# alp-development

Development repository of **alpbahOS**: source, build scripts, the `alp` package manager, profiles, decisions, handoff
notes and test records. **Downloads, the install guide, release notes, system updates and the devlog are in
[Yoursel71/alpbahOS](https://github.com/Yoursel71/alpbahOS)** (D194). alpbahOS is developed by one person with AI help
(Claude); the notes in `docs/handoffs/` are those working sessions.

![alpbahOS logo](docs/assets/alpbahOS-logo.png)

alpbahOS is a Turkish desktop Linux system built from Linux From Scratch (LFS) for x86_64 PCs, with a 32-bit multilib user space. It is made for schools and for people moving from Windows. The desktop is KDE Plasma (Wayland) with a Windows-style bottom taskbar and Start menu. Software comes from the `alp` package manager and from Flathub.

**Documentation site (Turkish):** https://yoursel71.github.io/alpbahOS/ (source in the showcase repo's `site/`). **Landing page:** [`website/`](website/).

![alpbahOS desktop](website/public/images/selected/screens/01-masaustu.webp)

## Status

alpbahOS is a **beta**; there is no stable release yet. Test ISOs are on the [Internet Archive](https://archive.org/details/alpbahos-beta-0.9-r53e) (from R53 on, one file); R52 and earlier are split into parts in GitHub *pre-releases*.

| Round | Date | What changed |
|---|---|---|
| [R53e](https://github.com/Yoursel71/alpbahOS/releases/tag/beta-0.9-r53e-20261128) ([Internet Archive](https://archive.org/details/alpbahos-beta-0.9-r53e)) | 2026-11-28 | R53d with updates up to 2026.11.28.5: fstab disks mount at boot again (installer no longer writes a tmpfs /tmp line), the original logo on the Start button, real alpbahOS Solid theme previews |
| [R53d](https://github.com/Yoursel71/alpbahOS/releases/tag/beta-0.9-r53d-20261127) ([Internet Archive](https://archive.org/details/alpbahos-beta-0.9-r53d)) | 2026-11-27 | R53c with all signed updates up to 2026.11.27.6 applied: update notifier, `.exe` helper, step-by-step Welcome, Oyun Modu, Sistem Kontrolü, Dolphin MTP/SFTP, Discord/Roblox access in Türkiye |
| [R53c](https://github.com/Yoursel71/alpbahOS/releases/tag/beta-0.9-r53c-20261126) ([Internet Archive](https://archive.org/details/alpbahos-beta-0.9-r53c)) | 2026-11-26 | File previews (KIO thumbnails), Bluetooth audio (PipeWire bluez5 + SBC), CJK fonts, Bash with ble.sh as the default shell, installer writes the host name, fastfetch brand logo, sharper 1080p wallpapers, `ssh`, `lspci`, `lsusb`, `nano`, `htop`, exFAT tools |
| [R52](https://github.com/Yoursel71/alp-development/releases/tag/beta-0.9-r52-all-fixes-20261125) | 2026-11-25 | "Install alongside Windows" on UEFI/GPT disks, lossless 4K wallpapers, signed system updater |
| [R51d](https://github.com/Yoursel71/alp-development/releases/tag/beta-0.9-r51d-rebuilt-20261125) | 2026-11-25 | Video wallpapers, disk encryption page in the installer, Turkish Plymouth passphrase box |
| [R50d](https://github.com/Yoursel71/alp-development/releases/tag/beta-0.9-r50d) | 2026-11-14 | Fixes for the real-PC freeze, NVIDIA after install, MirazParted, safe-graphics boot entry |

**Tested:**

- QEMU (BIOS and UEFI): live session, installs (MSDOS and GPT, LUKS), installed boot, printing, the Welcome app.
- Real PC (Ryzen 7 5700, RTX 5060, 2026-11-13 → 11-25): USB boot, install, NVIDIA proprietary driver (`alp install nvidia`), Plasma Wayland, sound, wired network, Wi-Fi (ASUS USB-N14 / RT5372, 2026-11-27), Bluetooth audio (after the R53 fix), Steam (Flatpak), daily use of an R52 install.

**Known gaps** (full list in [docs/BACKLOG.md](docs/BACKLOG.md)): no NVIDIA video decode (nvidia-vaapi-driver), no Windows shares (SMB) in Dolphin yet, the system `ffmpeg` has no H.264/VP9 encoder (screen recording fails), no Secure Boot.

## Download and install

1. Download the newest ISO from the [Internet Archive](https://archive.org/details/alpbahos-beta-0.9-r53e): `alpbahos-beta-0.9-2026-11-28-r53e.iso` (6.3 GB, one file; there is also a torrent link). All alpbahOS wallpapers are a zip on the [R53d page](https://archive.org/details/alpbahos-beta-0.9-r53d).
2. Check the file: `sha256sum alpbahos-beta-0.9-2026-11-28-r53e.iso` must print `b87e8e480663d82348dc92fb7235277971466e169b94c12b84f2f67faa4f2b8d` (also in the `.sha256` file next to it).
3. Release notes for each round are on GitHub ([R53e](https://github.com/Yoursel71/alpbahOS/releases/tag/beta-0.9-r53e-20261128)); from R53 on the ISO itself is only on the Internet Archive. Older rounds (R52 and before) have their ISO split into ~1.9 GB parts in their [GitHub pre-release](https://github.com/Yoursel71/alp-development/releases); join them with `birlestir.sh` or `birlestir.bat`.
4. Write it to a USB stick (for example with Ventoy or KDE ISO Image Writer) and boot from it. Secure Boot must be off.
5. Start the installer from the desktop. Back up your data first; the installer can erase or resize disks.
6. Installed **R53c** earlier? Run `sudo alpbahos-update` once: R53c has no update notifier; after that, new updates are announced at login.

## Using alpbahOS

- `alp search <word>` searches the alp catalog, Flathub and the Debian box; `sudo alp install <package>` installs from the first one that has it. `alp info <package>` shows a Turkish summary.
- `sudo alp upgrade` updates everything in one go: the signed system update, alp packages, Flatpak apps and the Debian box.
- `apt install ...` prints the alp command to use instead.
- System updates: **alpbahOS Güncelleme** in the menu, or `sudo alpbahos-update`. Updates are signed and can be rolled back. New fixes now arrive this way instead of new ISOs (D188); the latest is 2026.11.26.1 (R53 fixes, driver install progress, lighter video wallpaper).
- NVIDIA: `sudo alp install nvidia`, or pick the driver on the installer's drivers page.

## Documents

- [CURRENT.md](CURRENT.md): current state
- [docs/DECISIONS.md](docs/DECISIONS.md): decisions with IDs
- [docs/MASTER_PLAN.md](docs/MASTER_PLAN.md): plan and milestones
- [docs/BACKLOG.md](docs/BACKLOG.md): tasks, acceptance criteria, status
- [docs/WORKLOG.md](docs/WORKLOG.md): history (not rewritten)
- [docs/verification/](docs/verification/): test evidence and logs
- Turkish documentation site: `site/` in [Yoursel71/alpbahOS](https://github.com/Yoursel71/alpbahOS) (VitePress, GitHub Pages)
- [website/](website/): landing page

## Build

- Builds run locally from the finished LFS root (`r4-root`), see [scripts/rebuild/](scripts/rebuild/). The ISO build script checks the alp trust gate, the live user, the installer configuration and every overlay file before it writes the image.
- Each release needs the owner's approval.
- Docs site: in the showcase repo, `cd site && npm ci && npm run dev`.

## License

- Project code: GPL-3.0, see [LICENSE](LICENSE) (D109).
- Third-party components keep their own licenses (D109); for example Noto Sans CJK (SIL OFL 1.1) and ble.sh (BSD-3-Clause).
