#!/bin/bash
# GLASS-01 / PERF-01 (R51): compare Solid and Glass in a running Plasma session and always end on Solid (D116: Solid is
# the default; Glass is an option). Run it inside the desktop session (not over SSH without WAYLAND_DISPLAY).
# Output: ~/glass-test/<date>/{solid,glass}-idle.json, {solid,glass}.png screenshots, summary.txt.
# Usage: bash glass-test.sh [--zorla]   (--zorla = apply Glass even on a software renderer; marked in the summary)
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
OUT=$HOME/glass-test/$(date +%Y%m%d-%H%M); mkdir -p "$OUT"
FORCE=""; [ "${1:-}" = --zorla ] && FORCE="--zorla"
G=$(command -v alpbah-gorunum || echo "$HERE/../desktop/bin/alpbah-gorunum")
M=$HERE/collect_session_metrics.py
[ -f "$M" ] || M=$(command -v collect_session_metrics.py || true)
log() { echo "[glass-test] $*" | tee -a "$OUT/summary.txt"; }
shot() { # <name>
  if command -v spectacle >/dev/null; then spectacle -b -n -f -o "$OUT/$1.png" >/dev/null 2>&1; sleep 1; fi
}
snap() { # <label>
  sleep 8   # let KWin settle after the effect change
  [ -n "$M" ] && python3 "$M" --label "$1-idle" --out "$OUT/$1-idle.json" 2>>"$OUT/summary.txt"
  shot "$1"
}
log "start $(date -Is), renderer: $(python3 "$G" durum 2>&1 | tr '\n' ' ')"
trap 'python3 "$G" solid >/dev/null 2>&1; log "back on Solid"' EXIT
python3 "$G" solid >>"$OUT/summary.txt" 2>&1; snap solid
if python3 "$G" glass $FORCE >>"$OUT/summary.txt" 2>&1; then
  [ -n "$FORCE" ] && log "WARNING: Glass was forced (software renderer?), numbers are a separate row"
  snap glass
  if [ -n "$M" ]; then
    python3 - "$OUT" <<'PY' | tee -a "$OUT/summary.txt"
import json, sys, os
o = sys.argv[1]
try:
    a = json.load(open(os.path.join(o, "solid-idle.json"))); b = json.load(open(os.path.join(o, "glass-idle.json")))
    print(f"memory used MiB: solid {a['memory']['used_mib']} -> glass {b['memory']['used_mib']}")
    print(f"user PSS MiB: solid {a['user_pss_mib']} -> glass {b['user_pss_mib']}")
except Exception as e:
    print("compare skipped:", e)
PY
  fi
else
  log "Glass was refused (see above); only Solid was measured"
fi
log "done, results in $OUT"
