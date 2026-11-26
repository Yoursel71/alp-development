#!/bin/bash
# R53 kurulu sistem oturumu (QEMU, UEFI kurulumu I2, -snapshot): açılış + giriş + Hoş Geldin videosu, temiz ekran
# görüntüleri, misafirde kontrol betiği (sunucu/k) ve niş hata taraması. Ana makinede kullanıcı olarak çalışır.
# Kullanım: r53-oturum.sh [disk.raw]
set -u
B=/home/yrslf/alpbahOS/scratch-lfs-bench
W=/home/yrslf/alpbahos-r53/repo/scripts/rebuild/image
IMG=${1:-$B/images/inst-uefi-gpt-r53.raw}
R=$B/lfs13-logs/iso-beta-0.9/r53/OTURUM
FOTO=/home/yrslf/alpbahos-r53/fotolar-qemu
VID=/home/yrslf/alpbahos-r53/videolar
KAYIT=/home/yrslf/alpbahos-r53/qemu-kayit.py
FF=/home/yrslf/araclar/ffmpeg/bin/ffmpeg
PW=$(cat $B/test-secrets/r53.pw)
mkdir -p "$FOTO" "$VID"
Q="python3 $W/qmpctl.py $R"
log() { echo "[$(date +%T)] $*"; }

# r20-lanes.sh'teki Türkçe-Q yazma işlevi
tq() { local s="$*" i c
  for ((i=0; i<${#s}; i++)); do c=${s:i:1}
    case $c in
      -) $Q key equal ;; i) $Q key apostrophe ;; '*') $Q key minus ;; .) $Q key slash ;;
      /) $Q combo shift 7 ;; ' ') $Q key spc ;; *) $Q text "$c" ;;
    esac
  done; }
foto() { $Q shot "$1" > /dev/null; "$FF" -v error -y -i "$R/$1.ppm" "$FOTO/$1.png"; echo "foto $1"; }
kayit_bas() { rm -f "$VID/$1.mp4.dur"; python3 "$KAYIT" "$R/rec.sock" "$VID/$1.mp4" --fps 12 --sure "${2:-300}" > "$R/kayit-$1.log" 2>&1 & KPID=$!; }
kayit_bitir() { touch "$VID/$1.mp4.dur"; wait $KPID; tail -2 "$R/kayit-$1.log"; }
calistir() { $Q combo alt spc; sleep 2; tq "$1"; sleep 2; $Q key ret; }

R=$B/lfs13-logs/iso-beta-0.9/r53/OTURUM2; rm -rf "$R"; mkdir -p "$R"; Q="python3 $W/qmpctl.py $R"
log "VM2 başlıyor"
EXTRA_ARGS="-snapshot" ACCEL=kvm bash $W/vm-start.sh uefi "" "$R" "$IMG" virtio 6G > /dev/null
sleep 90; $Q click 622 474; sleep 1; tq "$PW"; $Q key ret; sleep 50
foto 20-hosgeldin-ilk
$Q click 270 704; sleep 4; foto 21-masaustu-temiz
calistir konsole; sleep 6
tq "curl -so w 10.0.2.2/w"; $Q key ret; sleep 3; tq "bash w"; $Q key ret
for i in $(seq 1 180); do [ -s /home/yrslf/alpbahos-r53/sunucu/up/nis-r53.txt ] && break; [ $((i % 20)) -eq 0 ] && $Q key shift; sleep 5; done
sleep 3; foto 22-nis-sonuc
$Q quit
for i in $(seq 1 30); do pgrep -f "qemu-system.*$R/" > /dev/null || break; sleep 1; done
log "oturum2 bitti"
