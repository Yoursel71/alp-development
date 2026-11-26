# Round 53 scripts (2026-11-25/26, built on the owner's R52 install, not Fedora)

Record: [docs/verification/round-53-2026-11-25.md](../../../docs/verification/round-53-2026-11-25.md).

| File | What it does | Runs on |
|---|---|---|
| `build-r53.sh` | `build-r52.sh` + the R52 and R53 overlays (`stage-r52`, `stage-r53`), JPG removal, `ldconfig`/`fc-cache`, per-file and `ldd` checks. `TAG=r53c sudo bash build-r53.sh` | host (root) |
| `araclari-derle.sh` | builds exfatprogs, pciutils, usbutils, nano, htop, OpenSSH into `stage-r53` (DESTDIR, no install) | host |
| `bluetooth-ses-kur.sh` | builds SBC + PipeWire 1.6.8 bluez5 plugins and installs them on a running R52 system | host (sudo) |
| `stage-r53-manifest.txt` | sha256 of every overlay file (binaries are not in Git); `overlay-text/` holds the text files | |
| `qemu.sh` | QEMU from the virt-manager Flatpak extension (alpbahOS has no system QEMU); copy to `~/.local/bin/qemu-system-x86_64` for the lane scripts | host |
| `qemu-kayit.py` | screen recording of a VM through QMP `screendump` (12 fps PNG → H.264) | host |
| `r53-oturum*.sh` + `guest/` | installed-system sessions: login, screenshots, video, guest checks (`guest/k`), app launcher (`guest/g`), config dump + niche scan (`guest/w`); `guest/sunucu.py` serves them on 127.0.0.1:80 (guest sees 10.0.2.2) | host |
| `niche-scan.sh` | read-only scan for missing plugins/codecs/fonts/tools; gate: 0 HATA | host or guest |
| `guncelleme-hazirla.py` | system update 2026.11.26.1 (sequence 2) from `stage-r53` + the 2026.11.25.1 manifest; output is **unsigned** | host |
| `kurgu.sh` | edits the showcase video from the session recordings | host |
