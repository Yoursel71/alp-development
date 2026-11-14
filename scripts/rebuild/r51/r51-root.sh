#!/bin/bash
# Round 51 (2026-11-14), COSMETIC round: root changes applied to the live r4-root (single writer). A read-only snapshot
# r4-snapshots/r4-before-r51 is taken first. Each step is one record:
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
  snapshot|wallpapers|check) "step_$1" ;;
  all) step_snapshot; step_wallpapers; step_check ;;
  *) die "usage: r51-root.sh snapshot|wallpapers|check|all" ;;
esac
