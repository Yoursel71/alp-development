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
rm -rf "$R"; mkdir -p "$R" "$FOTO" "$VID"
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

log "VM başlıyor ($IMG)"
EXTRA_ARGS="-snapshot -qmp unix:$R/rec.sock,server=on,wait=off" ACCEL=kvm bash $W/vm-start.sh uefi "" "$R" "$IMG" virtio 6G > /dev/null
sleep 1
# --- video 1: açılış, giriş ekranı, giriş, Hoş Geldin
kayit_bas 01-acilis-giris-hosgeldin 240
sleep 90; foto 01-giris-ekrani
$Q click 622 474; sleep 1; tq "$PW"; $Q key ret
sleep 50; foto 02-hosgeldin
kayit_bitir 01-acilis-giris-hosgeldin

# --- Hoş Geldin: "Şimdilik geç" (sol alt düğme), masaüstü
$Q key esc; sleep 3; foto 03-masaustu

# --- video 2: masaüstü turu
kayit_bas 02-masaustu-turu 300
$Q key meta_l; sleep 3; foto 04-baslat-menusu; sleep 2; $Q key esc; sleep 2
calistir dolphin; sleep 6; foto 05-dolphin; sleep 3
$Q combo alt f4; sleep 2
calistir konsole; sleep 6
tq "fastfetch"; $Q key ret; sleep 4; foto 06-terminal-fastfetch; sleep 3
tq "alp search vlc"; $Q key ret; sleep 4; foto 07-terminal-alp; sleep 2
$Q combo alt f4; sleep 2
kayit_bitir 02-masaustu-turu

# --- ayarlar ve uygulamalar: Konsole'dan "bash g <kod>" (KRunner'da _ yazılamıyor)
calistir konsole; sleep 6; tq "curl -so g 10.0.2.2/g"; $Q key ret; sleep 3; $Q combo alt f4; sleep 2
ac() { calistir konsole; sleep 6; tq "bash g $1"; $Q key ret; sleep "$2"; foto "$3"; $Q combo alt f4; sleep 3; }
ac wp 9 08-ayarlar-duvarkagidi
ac renk 8 09-ayarlar-renkler
ac bilgi 8 10-sistem-bilgisi
ac izle 9 11-sistem-monitoru
ac dol 7 12-dolphin-duvarkagitlari
ac ofis 15 13-libreoffice
ac guncel 10 14-guncelleme

# --- kontrol betiği (sunucu/k) Konsole'da
calistir konsole; sleep 6
tq "curl -so k 10.0.2.2/k"; $Q key ret; sleep 3
tq "bash k"; $Q key ret
for i in $(seq 1 60); do [ -s /home/yrslf/alpbahos-r53/sunucu/up/nis-r53.txt ] && break; sleep 5; done
sleep 3; foto 15-kontrol-sonuc
log "kontrol: $(ls -la /home/yrslf/alpbahos-r53/sunucu/up/)"
$Q quit
for i in $(seq 1 30); do pgrep -f "qemu-system.*$R/" > /dev/null || break; sleep 1; done
log "oturum bitti"
