#!/bin/bash
# Round 51 (2026-11-14), COSMETIC round: root changes applied to the live r4-root (single writer). A read-only snapshot
# r4-snapshots/r4-before-r51 is taken first. Each step is one record:
#   plymouth    alpbahos-plymouth-theme 0.9-r51: Turkish passphrase prompt + entry box
#   greeter     alpbahos-greeter-r51: CursorTheme=breeze_cursors + Main.qml handler parameters (GREETER-02)
#   video       alpbahos-video-wallpaper-r51: Plasma wallpaper type org.alpbahos.video + 2 pixel-art loops
#   wallpapers  alpbahos-wallpapers-r51: selectable wallpaper packages (Topo, Göl, ...), built by make-wallpaper-packages.sh
# Usage: r51-root.sh <snapshot|wallpapers|check|all>   (run as root, no chroot of r4-root may be active)
set -euo pipefail
export LC_ALL=C
[ "$(id -u)" -eq 0 ] || { echo "run as root"; exit 1; }
SB=/home/yrslf/alpbahOS/scratch-lfs-bench
WT=$(cd "$(dirname "$0")/../../.." && pwd)
SNAP=$SB/r4-root
RO=$SB/r4-snapshots/r4-before-r51
RC=$SB/r51
HOME_WP=/home/yrslf/alpbahOS-wallpapers/animated
LED=$SB/r4-ledger/r51
ALP=$WT/docs/handoffs/ai/alp-prototype/alp.py
LIB=$WT/scripts/rebuild/r4/r4_lib.py
REC=$WT/scripts/rebuild/r8/stage-record-r8.py
HELPER=$WT/docs/handoffs/ai/alp-prototype/helpers/nvidia-stage.py
die() { echo "r51-root: $*" >&2; exit 1; }
log() { echo "[r51-root $(date +%T)] $*"; }
mkdir -p "$RC" "$LED"
record() { # <name> <version> <stage> [EXCLUDE...]  (same steps as integrate-trust.sh record())
  local name=$1 ver=$2 stage=$3; shift 3; local dir=$LED/$name man sha
  mkdir -p "$dir"
  REPLACE=1 python3 "$REC" "$SNAP" "$ALP" "$dir" "$stage" "$name" "$ver" "$@" > "$dir/record.log" 2>&1 || { cat "$dir/record.log"; die "record $name failed"; }
  man=$dir/manifest.json
  sha=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["package"]["source"]["sha256"])' "$man")
  python3 "$LIB" transfer --root "$SNAP" --alp "$ALP" --manifest "$man" --name "$name" --version "$ver" --log "$dir/transfers.tsv"
  python3 "$ALP" --root "$SNAP" adopt-base --manifest "$man" --name "$name" --version "$ver" --source-sha256 "$sha" > "$dir/adopt.log" 2>&1 \
    || { cat "$dir/adopt.log"; die "adopt-base $name failed"; }
  log "recorded $name $ver ($(python3 -c 'import json,sys; print(len(json.load(open(sys.argv[1]))["entries"]))' "$man") entries); $(cat "$dir/adopt.log")"
}


step_snapshot() {
  [ ! -e "$RO" ] || die "$RO exists"
  findmnt -rn -o TARGET | grep -q "^$SNAP/" && die "something is mounted under r4-root (a writer is active)"
  pgrep -f "chroot $SNAP" > /dev/null && die "a chroot of r4-root is running"
  btrfs subvolume snapshot -r "$SNAP" "$RO" > /dev/null
  log "read-only snapshot $RO"
}
fresh() { local s=$RC/stage-$1; rm -rf "$s"; mkdir -p "$s"; echo "$s"; }
step_wallpapers() {
  local S P; S=$(fresh wallpapers); P=$WT/branding/alpbahos-brand/wallpaper-extra
  [ -d "$P" ] || die "no $P (run scripts/rebuild/r51/make-wallpaper-packages.sh first)"
  mkdir -p "$S/usr/share/wallpapers"; cp -a "$P/." "$S/usr/share/wallpapers/"
  find "$S" -type d -exec chmod 755 {} +; find "$S" -type f -exec chmod 644 {} +
  record alpbahos-wallpapers-r51 0.9-r51 "$S"
  log "wallpaper packages in r4-root: $(ls -d "$SNAP"/usr/share/wallpapers/alpbahOS-* | wc -l)"
}
step_plymouth() {
  # Turkish passphrase prompt + rounded entry box (branding/plymouth-theme). Same record name as r23 (REPLACE=1).
  local S; S=$(fresh plymouth)
  install -d -m 755 "$S/usr/share/plymouth/themes/alpbahos"
  install -m 644 "$WT"/branding/plymouth-theme/alpbahos/* "$S/usr/share/plymouth/themes/alpbahos/"
  record alpbahos-plymouth-theme 0.9-r51 "$S"
  [ -f "$SNAP/usr/share/plymouth/themes/alpbahos/box.png" ] || die "box.png missing after record"
  log "plymouth theme updated"
}
step_greeter() {
  # GREETER-02: installed cursor theme in the greeter; Main.qml signal handlers with formal parameters (Qt 6 way).
  local S T=usr/share/sddm/themes/alpbahos/Main.qml; S=$(fresh greeter); mkdir -p "$S/etc" "$S/${T%/*}"
  grep -q '^CursorTheme=$' "$SNAP/etc/sddm.conf" || die "sddm.conf CursorTheme is not empty (already done?)"
  sed 's/^CursorTheme=$/CursorTheme=breeze_cursors/' "$SNAP/etc/sddm.conf" > "$S/etc/sddm.conf"
  chmod --reference="$SNAP/etc/sddm.conf" "$S/etc/sddm.conf"; chown --reference="$SNAP/etc/sddm.conf" "$S/etc/sddm.conf"
  [ "$(grep -c '^ *onLoginRequest: {$' "$SNAP/$T")" = 2 ] || die "expected 2 onLoginRequest handlers in Main.qml"
  sed 's/^\( *\)onLoginRequest: {$/\1onLoginRequest: (username, password) => {/' "$SNAP/$T" > "$S/$T"
  chmod --reference="$SNAP/$T" "$S/$T"; chown --reference="$SNAP/$T" "$S/$T"
  record alpbahos-greeter-r51 0.9-r51 "$S"
  grep -q '^CursorTheme=breeze_cursors$' "$SNAP/etc/sddm.conf" && grep -c 'onLoginRequest: (username, password) =>' "$SNAP/$T"
}
step_video() {
  # Video wallpaper plugin (QML only) + the two pixel-art loops; default wallpaper stays static.
  local S V=$HOME_WP; S=$(fresh video); mkdir -p "$S"
  cp -a "$WT/branding/alpbahos-brand/video-wallpaper/plugin/usr" "$S/"
  rm -f "$S/usr/share/alpbahos/animated-wallpapers/.gitignore"
  for n in gol deniz; do
    [ -f "$V/$n-pixel-loop-1080p.mp4" ] || die "no $V/$n-pixel-loop-1080p.mp4"
    install -m 644 "$V/$n-pixel-loop-1080p.mp4" "$S/usr/share/alpbahos/animated-wallpapers/$n.mp4"
  done
  find "$S" -type d -exec chmod 755 {} +; find "$S" -type f -exec chmod 644 {} +
  record alpbahos-video-wallpaper-r51 0.9-r51 "$S"
  [ -f "$SNAP/usr/share/plasma/wallpapers/org.alpbahos.video/contents/ui/main.qml" ] && log "video wallpaper plugin + $(ls "$SNAP"/usr/share/alpbahos/animated-wallpapers | wc -l) videos in r4-root"
}
step_check() {
  mount --bind /dev "$SNAP/dev"; mount -t proc proc "$SNAP/proc"
  for c in "check" "list"; do
    set +e; out=$(chroot "$SNAP" /usr/bin/env -i PATH=/usr/bin:/usr/sbin:/bin:/sbin LC_ALL=C python3 /usr/lib/alp/alp.py $c 2>&1); r=$?; set -e
    log "chroot alp $c: rc=$r, $(printf '%s\n' "$out" | tail -n 1 | cut -c1-100)"
  done
  umount "$SNAP/proc"; umount "$SNAP/dev"
  bash "$WT/scripts/rebuild/trust/iso-gate.sh" --auto "$SNAP" && log "iso-gate --auto: PASS"
}
case "${1:-}" in
  snapshot|wallpapers|plymouth|greeter|video|check) "step_$1" ;;
  all) step_snapshot; step_wallpapers; step_plymouth; step_greeter; step_video; step_check ;;
  *) die "usage: r51-root.sh snapshot|wallpapers|plymouth|greeter|video|check|all" ;;
esac
