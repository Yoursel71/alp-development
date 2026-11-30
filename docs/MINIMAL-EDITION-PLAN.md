# alpbahOS Minimal edition — plan

Status: **approved by the owner on 2026-11-30 with the default answers (section 10); work starts when the owner says so.** Decision: [D195](DECISIONS.md). Backlog: MINI-01 in [BACKLOG.md](BACKLOG.md).
Nothing in this plan has been built or tested yet. Every number below is an estimate or a target, not a result.

## 0. What the owner decided (2026-11-30)

- A **separate edition** next to the KDE edition: two ISOs. The KDE edition stays as it is.
- Desktop: **LXQt**. Display server: **X11** (Xorg); no Wayland session in this edition.
- Write the plan first; work starts after approval. Work then runs continuously (autonomous), within the resource rules in section 9.

Goal: the same alpbahOS (alp, Turkish, brand, Windows-style taskbar, installer, signed updates) with a much lighter desktop for old PCs.
Idle memory: the KDE edition measured 897.7 MiB at 4 GiB in QEMU (round 51d, B2). Working target for the minimal edition: **at or below 600 MiB at 4 GiB in QEMU**. It is published only after it is measured (D135).

## 1. Decision map (KDE edition → minimal edition)

"Keep" = same as the KDE edition. "Change" and "drop" become part of D195 once the owner approves this plan; rows marked **Q** need an answer (section 10).

| Decision | Topic | Minimal edition |
|---|---|---|
| D110 | Name | `alpbahOS` plus an edition name (**Q1**) |
| D111, D129 | Multilib, Steam | Keep |
| D113, D114, D193 | Brand, Atatürk theme, original logo | Keep: same wallpapers, same mark; Atatürk theme selectable in Welcome |
| D115 | Windows-style bottom taskbar + Start | Keep: `lxqt-panel` at the bottom, Fancy Menu as Start |
| D116, D117 | Solid/Glass, animations | Change: Solid only, no Glass, no window animations (Openbox has no compositor) |
| D118 | Shortcuts from one source | Keep: new generator backend writes the LXQt global-keys and Openbox files from `profiles/shortcuts/shortcuts.json` |
| D187 | Konsole + Bash/ble.sh | Change terminal to QTerminal; same Bash, ble.sh and `/etc/bashrc` |
| D120 | Turkish UI, Turkish Q, Europe/Istanbul | Keep (LXQt has Turkish translations; keyboard through `setxkbmap`) |
| D121, D191 | System Settings + Welcome | Change: LXQt Configuration Center + the alpbahOS Welcome app, ported (section 4, P4). The Welcome layout choice (Windows-style / alpbahOS) becomes one fixed Windows-style layout (**Q6**) |
| D122–D126 | alp, store, Flathub, user-started updates | Keep. Discover is not in the KDE edition either (STORE-01 partial), so nothing changes there |
| D127 | Preinstalled apps | Change (**Q2**) |
| D128, D134 | Mesa preinstalled, NVIDIA one-click | Keep; NVIDIA on X11 must be verified (risk R1) |
| D131 | LibreOffice handles Word files | Keep; if LibreOffice is not preinstalled it is offered on the first Office file (existing feature) |
| D132 | Xwayland | Not needed (native X11) |
| D133 | KScreenLocker | Change: XScreenSaver lock (Win+L) if BLFS 13.1 has it, else the first BLFS-listed X11 locker that passes the lock row |
| D135 | 4 GiB PC, idle ≤ 1 GiB | Keep, with the stricter working target above |
| D136–D139 | BIOS+UEFI, live + installer, Calamares, LUKS | Keep. Calamares still needs Qt, KF6 parts and kpmcore |
| D155–D160 | GRUB theme, Plymouth | Keep; GRUB titles name the edition |
| D188, D192 | Signed updates, ISO respin | Keep, with a **separate update channel** (section 6) |
| D189 | `.exe` helper | Keep (kdialog stays) |
| D190 | zapret on for everyone | Keep |
| — | Video wallpaper | Drop (**Q3**) |
| — | Win+V clipboard history (Klipper) | **Q4** |

## 2. Base root and work location

- **`r4-root` is never written.** It is a read-only input. `/mnt/hdd` is ext4, so the btrfs snapshots the old chain scripts take are not available, and no other backup of `r4-root` exists on this PC (checked 2026-11-30: `scratch-lfs-bench/` holds only `r4-root`).
- **Base = the shipped KDE product**, not `r4-root`: the r53e squashfs (it already carries the updates through 2026.11.28.5, sequence 17) plus updates 18-20 (through 2026.11.29.1), downloaded from the published `system-updates-v1` channel, signature checked against the pinned public key, and applied the way `scripts/updates/iso-yenile.sh` does it (local payload folders only go up to sequence 8). `r4-root` alone lacks the R52/R53 overlays and 20 updates, and most of those files are not alp records (R54-PKG-01 is open).
- **Work root**: `~/alpbahos-mini/root` on the NVMe (about 25 GB; 370 GB free on 2026-11-30). A packed copy of the base (`~/alpbahos-mini/base.tar.zst`) is the rollback point, since there are no snapshots.
- **Removing KDE** uses two lists, both logged path by path:
  1. alp ledger packages: `alp remove` in the work root's chroot (Plasma, KWin, Dolphin, Konsole, Gwenview, Ark, Kate, plasma-nm, plasma-pa, bluedevil, powerdevil, KScreenLocker, polkit-kde-agent, xdg-desktop-portal-kde, …).
  2. Files that came from overlays and updates (not in the ledger): a list generated from the stage manifests and the update manifests, reviewed by hand before it runs.
- **Kept KDE parts**: the KF6 frameworks Calamares/kpmcore, kdialog and Okular need; Solid and KIdleTime (`lxqt-powermanagement`); libkscreen (`lxqt-config-monitor`); KWallet as the Secret Service, unless the RAM row shows it is not worth it.
- Gates after removal: `ldd` over every ELF file in the root (as `build-r53.sh` does), `alp check`, the niche scan (`scripts/rebuild/r53/niche-scan.sh`, 0 HATA).

## 3. Component map

| Role | KDE edition | Minimal edition |
|---|---|---|
| Session, window manager | plasma-workspace, KWin (Wayland) | `lxqt-session` + Openbox, no compositor (fallback: the already built `kwin-x11` if Openbox fails a row) |
| Taskbar, Start | plasmashell, Kickoff | `lxqt-panel`, Fancy Menu |
| Files, desktop icons | Dolphin | PCManFM-Qt |
| Terminal | Konsole | QTerminal |
| Settings | System Settings | `lxqt-config` (appearance, input, monitor, locale, …) |
| Network | plasma-nm | `nm-applet` (network-manager-applet + libnma, GTK 3; new records). The Wi-Fi polkit rule (WIFI-SECRETS-01) stays |
| Sound | plasma-pa | `lxqt-panel` volume plugin + pavucontrol-qt |
| Bluetooth | bluedevil | Blueman if BLFS 13.1 has it, else none in the first release |
| Notifications | Plasma | `lxqt-notificationd` |
| Power, battery | PowerDevil | `lxqt-powermanagement` |
| Lock screen | KScreenLocker | XScreenSaver (D133 row) |
| Screenshots (SHOT-CLIP-01, Win+Shift+S) | Spectacle | Spectacle stays first (runs on X11, MP4 recording just shipped); ScreenGrab if the RAM row needs it |
| Images, archives, text, PDF | Gwenview, Ark, Kate/KWrite, Okular | LXImage-Qt, LXQt Archiver, FeatherPad (if in BLFS 13.1, else KWrite), Okular |
| Polkit agent, portal | polkit-kde-agent, xdg-desktop-portal-kde | `lxqt-policykit`, `xdg-desktop-portal-lxqt` |
| Login | SDDM (Wayland greeter) | SDDM with the X11 greeter (`DisplayServer=x11`), same alpbahOS theme |

## 4. Phases

| Phase | Work | Output |
|---|---|---|
| **P0** Tools and inputs | Give the chain scripts a `ROOT` setting (`scripts/rebuild/r11/pkg-url-r11.sh` and the chain scripts hard-code `/home/yrslf/alpbahOS/scratch-lfs-bench` and `wt-t2-kisayol`, which no longer exist) and replace btrfs snapshots with tar checkpoints. Build the base root. The temporary catalog signing keys (`scratch-lfs-bench/alp-signing`, D173) were not found on this PC on 2026-11-30: make a new temporary key and an `alp-keyring` record for the minimal root only (the KDE edition is not touched). Check every package page (LXQt, Openbox, network-manager-applet, XScreenSaver, Blueman, FeatherPad) against the BLFS 13.1-systemd book; anything not in the book comes from upstream with two independent checksums (as nss-mdns did). | scripts, base root, package list with versions and checksums |
| **P1** LXQt stack | Build in book order, each package an alp record in the work root, `JOBS=4`; ISA audit after the chain (D146). | records, logs, audit |
| **P2** Remove KDE | Section 2 lists, gates. | removal log, gate results |
| **P3** Desktop profile | Bottom panel and Start menu (Windows-style), brand colours from `profiles/desktop/tokens.json` into the LXQt and Openbox themes and the Qt palette, Breeze icons, Inter/JetBrains Mono, wallpapers, SDDM X11, lock screen, shortcut generator backend (+ conflict check), default apps (`mimeapps.list`). | `profiles/desktop-lxqt/` (new), generated files |
| **P4** Port KDE-bound scripts | About 30 files under `profiles/` (30 on 2026-11-30) call Plasma or KDE tools (list: `grep -rlE "plasma\|kwriteconfig\|qdbus\|lookandfeeltool\|kwin\|dolphin\|konsole\|kdialog\|kioclient" profiles`). Main ones: Welcome apply step (`profiles/welcome/bin/alpbah-hosgeldin-uygula`: light/dark, Atatürk theme; the Windows/alpbahOS layout choice becomes one fixed Windows-style layout), Oyun Modu button, Sistem Kontrolü, `.exe` helper, update window and notifier, `kwallet-pam-onar`, `user-defaults`, `apps.json`. Each script checks the edition (`VARIANT_ID`) so one source serves both editions. | ported scripts |
| **P5** Edition-aware updates | Section 6. **Ship-blocker: done before the first minimal ISO.** | updater change, published to the KDE channel first |
| **P6** ISO | squashfs from the work root (zstd 15, same excludes as `build-iso.sh`); kernel modules stripped of debug info **in the work root only** (`strip --strip-debug` on `*.ko`; today 7.4 GB of modules carry debug info, about 0.2–0.3 GB of code and data). Module signing does not block this: the 7.1.8-alpbahos config has `CONFIG_MODULE_SIG=y` but no `MODULE_SIG_FORCE`, no `MODULE_SIG_ALL` and an empty key, and 200 sampled modules carry no signature (checked 2026-11-30); a module load test runs after the strip; boot records replayed from r53e (the `iso-yenile.sh` method) with edition GRUB titles; Calamares configuration checked for Plasma steps; `os-release` gets `VARIANT="Minimal"`, `VARIANT_ID=minimal`. Name `alpbahos-minimal-0.9-<date>-m1.iso`. | ISO + sha256 |
| **P7** Test harness and QEMU matrix | `plasma-test.sh`, `session-test.py`, `find-button-y.py` and the KWin perf scripts assume Plasma: new LXQt session checks (guest script served on 10.0.2.2 like `scripts/rebuild/r53/guest/`, QMP screendump and input). Run section 7. | records under `docs/verification/` |
| **P8** Real PC and release | Owner boots the ISO from the Ventoy USB on the RTX 5060 PC (Mesa first, then `alp install nvidia` on X11). Release only with the owner's approval (D108): Internet Archive only, GitHub pre-release notes + `.sha256` on the showcase repo, devlog entry (D194). | real-PC record, release |

## 5. Order and overlap

P0 → P1 (long builds run in the background) while P5 and the P3 design work go on → P2 → P3/P4 → P6 → P7 → P8. One writer at a time on the work root.

## 6. Updates for two editions

- Today `profiles/updates/system-update.py` checks only `ID=alpbahos` and there is one channel (`system-updates-v1`). A minimal install would take KDE payloads (and put Plasma files back), and nothing stops a minimal payload from reaching a KDE install.
- Proposal (technical choice, recorded as D196 when this plan is approved):
  - `os-release` of the minimal edition has `VARIANT_ID=minimal`; no `VARIANT_ID` means the KDE edition.
  - The updater picks its channel by edition: KDE stays on `system-updates-v1`; minimal uses `system-updates-minimal-v1` with its own sequence numbers.
  - Manifests get an `edition` field; the updater refuses a manifest whose edition is not its own (a missing field counts as KDE, so every published manifest stays valid).
  - `scripts/updates/make-update.py` gets `--edition`.
  - The updater change ships to the KDE channel first as a normal update and passes the usual overlay test there.
- Cost from then on: a fix that touches both editions is packed and tested twice.

## 7. Tests and exit criteria

| Row | Passed when |
|---|---|
| L1 | Live ISO reaches the LXQt desktop on BIOS and UEFI (QEMU, `qemu64` CPU) |
| I1, I2 | Calamares installs on BIOS/MSDOS and UEFI/GPT; first boot to the LXQt desktop; 0 failed units, 0 coredumps |
| B2 | Idle memory at 4 GiB after 10 minutes, same method as the KDE B2 row; result recorded against the 600 MiB target |
| APPS | Every preinstalled app starts; Firefox, VLC and Okular open a test file |
| KEYS | Every row of `shortcuts.json` does its action; no conflicts |
| LOCK | Win+L locks; the right password unlocks; a wrong one does not |
| NET, SOUND | Wired network, a Wi-Fi connection dialog through `nm-applet`, sound test through the panel |
| UPDATE | A minimal test update installs from the minimal channel; a KDE manifest is refused; the KDE edition still updates (overlay test) |
| SCAN | Niche scan 0 HATA, `ldd` gate clean, ISA audit clean |
| REAL | Owner's RTX 5060 PC: live boot, install, Mesa desktop, NVIDIA on X11 |

The edition is done when every row passes, the owner approves the look from screenshots, and the real-PC row passes. Rows not run are reported as "not run".

## 8. Risks

| ID | Risk | Plan |
|---|---|---|
| R1 | NVIDIA proprietary driver on X11 is untested; the 620.70.06 package was validated on Wayland only | P0: check the package carries the X driver and GLX libraries; fallback Mesa (nouveau) until fixed |
| R2 | Some packages may be missing from BLFS 13.1 | P0 check; upstream with two checksums, or drop the feature |
| R3 | The non-ledger removal list misses Plasma files or removes shared ones | reviewed list, `ldd` and niche-scan gates |
| R4 | The catalog key is a new temporary key, not a release key (D173 still open) | same status as the KDE edition; replaced before 1.0 |
| R5 | Calamares and kpmcore keep a large KF6 set | the gain is mostly RAM, less disk; recorded honestly |
| R6 | Tearing without a compositor (NVIDIA especially) | ForceFullCompositionPipeline on NVIDIA; KWin X11 fallback |
| R7 | HiDPI scaling on X11 is weaker than on Wayland | target is old PCs (1080p and below); recorded as a known limit |
| R8 | Two editions double the update work | section 6; batch fixes (owner rule) |
| R9 | Stripped kernel modules fail to load | modules are unsigned today (P6); if module signing is ever turned on, strip first and sign afterwards; P6 loads every module class (storage, network, GPU, sound) in QEMU before the ISO |

## 9. Resource rules

- Builds at most 4 workers (`JOBS=4`), inside a `systemd-run --scope` with `MemoryMax`, under `nice`/`ionice`.
- Long jobs under `systemd-inhibit` (the PC suspended once during a long upload).
- Before a heavy job, check for a running game and wait; no VM and render or build at the same time.
- Disk gate: at least 40 GiB free before a root copy or ISO job.

## 10. Owner questions (answered 2026-11-30: all defaults accepted)

| ID | Question | Answer (default accepted) |
|---|---|---|
| Q1 | Edition name | **alpbahOS Minimal** (or "alpbahOS Lite") |
| Q2 | Preinstalled apps | Firefox, VLC, Okular, PCManFM-Qt, QTerminal, LXImage-Qt, LXQt Archiver, FeatherPad. **LibreOffice not preinstalled**: offered on the first Office file and in Welcome |
| Q3 | Video wallpaper | Dropped in this edition |
| Q4 | Win+V clipboard history | Dropped in the first release (no clipboard manager in BLFS); added later if a light one passes review |
| Q5 | Window manager | Openbox (lightest); KWin X11 only as a fallback |
| Q6 | Welcome layout choice | One fixed Windows-style layout (the alpbahOS layout is not offered in this edition) |

## 11. Estimate (continuous autonomous work)

| Phase | Days |
|---|---|
| P0 | 1 |
| P1 | 1.5–2 (overlaps P5 and P3 design) |
| P2 | 1 |
| P3 | 2–3 |
| P4 | 2 |
| P5 | 1 |
| P6 | 1 |
| P7 | 2 |
| P8 | 1 + the owner's real-PC time |
| **Total** | **about 10 calendar days (8–14)** |

The 5–7 day figure given in chat on 2026-11-30 did not count four costs found while writing this plan: building the base from the shipped product instead of `r4-root`, chain scripts pointing to paths that no longer exist plus the missing catalog key, edition-aware updates, and a new test harness.
