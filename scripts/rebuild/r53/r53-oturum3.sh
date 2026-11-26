#!/bin/bash
# R53 kurulu sistem oturumu (QEMU, UEFI kurulumu I2, -snapshot): açılış + giriş + Hoş Geldin videosu, temiz ekran
# görüntüleri, misafirde kontrol betiği (sunucu/k) ve niş hata taraması. Ana makinede kullanıcı olarak çalışır.
# Kullanım: r53-oturum.sh [disk.raw]
set -u
B=/home/yrslf/alpbahOS/scratch-lfs-bench
W=/home/yrslf/alpbahos-r53/repo/scripts/rebuild/image
IMG=${1:-$B/images/inst-uefi-gpt-r53b.raw}
R=$B/lfs13-logs/iso-beta-0.9/r53/OTURUM
FOTO=/home/yrslf/alpbahos-r53/fotolar-qemu
VID=/home/yrslf/alpbahos-r53/videolar
KAYIT=/home/yrslf/alpbahos-r53/qemu-kayit.py
FF=/home/yrslf/araclar/ffmpeg/bin/ffmpeg
PW=$(cat $B/test-secrets/r53b.pw)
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

R=$B/lfs13-logs/iso-beta-0.9/r53b/OTURUM3; rm -rf "$R"; mkdir -p "$R"; Q="python3 $W/qmpctl.py $R"
FOTO=/home/yrslf/alpbahos-r53/fotolar-r53b; mkdir -p "$FOTO"
log "VM3 başlıyor"
EXTRA_ARGS="-snapshot -qmp unix:$R/rec.sock,server=on,wait=off" ACCEL=kvm bash $W/vm-start.sh uefi "" "$R" "$IMG" virtio 6G > /dev/null
sleep 1; kayit_bas r53b-acilis 200
sleep 85; foto 01-giris-ekrani; $Q click 622 474; sleep 1; tq "$PW"; $Q key ret
sleep 45; foto 02-hosgeldin; sleep 3
kayit_bitir r53b-acilis
$Q click 270 704; sleep 4; foto 03-masaustu
# hazırlık (kayıt dışı): g indir, ble önbelleği bir kez oluşsun
calistir konsole; sleep 6; tq "curl -so g 10.0.2.2/g"; $Q key ret; sleep 3; tq "clear"; $Q key ret; sleep 1; $Q combo alt f4; sleep 3
ac() { calistir konsole; sleep 5; tq "bash g $1"; $Q key ret; sleep "$2"; foto "$3"; sleep 2; $Q combo alt f4; sleep 2; }
kayit_bas r53b-tur 400
sleep 2; $Q key meta_l; sleep 4; foto 04-baslat-menusu; sleep 2; $Q key esc; sleep 2
calistir konsole; sleep 5; tq "clear"; $Q key ret; tq "fastfetch"; $Q key ret; sleep 5; foto 05-terminal-fastfetch
tq "alp search vlc"; $Q key ret; sleep 4; foto 06-terminal-alp; sleep 2; $Q combo alt f4; sleep 2
ac res 8 07-dolphin-onizleme
ac renk 7 08-ayarlar-renkler
ac bilgi 7 09-sistem-bilgisi
ac hos 6 10-hosgeldin
kayit_bitir r53b-tur
calistir konsole; sleep 6
tq "curl -so w 10.0.2.2/w"; $Q key ret; sleep 3; tq "bash w"; $Q key ret
for i in $(seq 1 120); do [ -s /home/yrslf/alpbahos-r53/sunucu/up/nis-r53.txt ] && break; [ $((i % 20)) -eq 0 ] && $Q key shift; sleep 5; done
sleep 3; foto 11-nis-sonuc
$Q quit
for i in $(seq 1 30); do pgrep -f "qemu-system.*$R/" > /dev/null || break; sleep 1; done
log "oturum3 bitti"
