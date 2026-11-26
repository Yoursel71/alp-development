#!/usr/bin/env bash
# alpbahOS niş hata taraması: "program var ama eklentisi/parçası yok" türü boşlukları arar.
# Bugün bulunanlar (önizleme eklentisi, Bluetooth ses, CJK font, hostname, JPG duvar kâğıdı)
# hep bu türdendi. Salt okunur; sudo gerektirmez; hiçbir şeyi değiştirmez.
# Kullanım: nis-hata-tarama.sh [rapor-dosyası]
set -u
OUT=${1:-$HOME/alpbahos-test-log/nis-hata-raporu-$(date +%Y%m%d-%H%M).txt}
exec > >(tee "$OUT") 2>&1
F=0; W=0; P=0
ok()   { P=$((P+1)); printf '  OK    %s\n' "$*"; }
warn() { W=$((W+1)); printf '  UYARI %s\n' "$*"; }
fail() { F=$((F+1)); printf '  HATA  %s\n' "$*"; }
sec()  { printf '\n== %s\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }
anyf() { local x; for x in "$@"; do [ -e "$x" ] && return 0; done; return 1; }
plug() { [ -e "$1" ] && ok "$2" || fail "$2 eksik ($1)"; }
PL=/usr/lib/plugins

echo "alpbahOS niş hata taraması — $(date -Is) — $(. /etc/os-release; echo "$PRETTY_NAME") — $(uname -r)"

sec "1. Ses (PipeWire eklentileri)"
SPA=/usr/lib/spa-0.2
for p in alsa audioconvert bluez5 v4l2 libcamera vulkan filter-graph; do
  case $p in
    bluez5) [ -e $SPA/bluez5/libspa-bluez5.so ] && ok "Bluetooth ses (bluez5)" || fail "Bluetooth ses eklentisi yok — BT hoparlör/kulaklık bağlanmaz";;
    libcamera) [ -d $SPA/libcamera ] && ok "libcamera" || warn "libcamera SPA yok — bazı dahili/MIPI kameralar görünmez";;
    *) [ -d $SPA/$p ] && ok "spa $p" || warn "spa $p yok";;
  esac
done
[ -e $SPA/bluez5/libspa-codec-bluez5-sbc.so ] && ok "BT codec SBC" || fail "BT codec SBC yok"
for c in aac aptx ldac lc3 opus; do [ -e $SPA/bluez5/libspa-codec-bluez5-$c.so ] && ok "BT codec $c" || warn "BT codec $c yok (kalite/LE Audio sınırlı)"; done
[ -e /usr/share/spa-0.2/bluez5/bluez-hardware.conf ] && ok "bluez-hardware.conf" || warn "bluez-hardware.conf yok"
for m in libpipewire-module-zeroconf-discover libpipewire-module-raop-discover libpipewire-module-echo-cancel libpipewire-module-filter-chain; do
  ls /usr/lib/pipewire-0.3/$m.so >/dev/null 2>&1 && ok "$m" || warn "$m yok"; done
have pactl && ok "pactl" || warn "pactl yok (pipewire-pulse araçları)"
have wpctl && [ "$(timeout 5 wpctl status 2>/dev/null | sed -n '/Sinks:/,/Sources:/p' | grep -c '\.')" -gt 0 ] && ok "en az bir ses çıkışı" || fail "ses çıkışı görünmüyor"

sec "2. Bluetooth"
if have bluetoothctl; then
  timeout 5 bluetoothctl show 2>/dev/null | grep -q 'Powered: yes' && ok "adaptör açık" || warn "adaptör yok/kapalı"
  [ "$(cat /sys/module/btusb/parameters/enable_autosuspend 2>/dev/null)" = N ] && ok "btusb autosuspend kapalı" || warn "btusb autosuspend açık (ucuz dongle'lar kopabilir)"
  journalctl -b -q --no-pager -u bluetooth 2>/dev/null | grep -q 'Protocol not available' && warn "bu açılışta 'Protocol not available' görüldü"
  grep -qi 'name' /etc/bluetooth/main.conf 2>/dev/null; [ "$(timeout 5 bluetoothctl show 2>/dev/null | awk '/Name:/{print $2}')" = localhost.localdomain ] && fail "BT adı localhost.localdomain (hostname yok)"
fi

sec "3. Dosya önizleme / KIO"
for t in imagethumbnail jpegthumbnail svgthumbnail textthumbnail directorythumbnail opendocumentthumbnail ffmpegthumbs exrthumbnail rawthumbnail gsthumbnail; do
  [ -e $PL/kf6/thumbcreator/$t.so ] && ok "önizleme $t" || { case $t in ffmpegthumbs) warn "video önizlemesi yok (ffmpegthumbs)";; gsthumbnail) warn "PDF/PS önizlemesi yok (kdegraphics-thumbnailers)";; rawthumbnail) warn "RAW foto önizlemesi yok";; exrthumbnail) warn "EXR önizlemesi yok";; *) fail "önizleme $t yok";; esac; }; done
for k in thumbnail sftp smb mtp recentlyused archive man fish filter; do
  anyf $PL/kf6/kio/$k.so $PL/kf6/kio/kio_$k.so && ok "KIO $k:/" || { case $k in thumbnail) fail "KIO thumbnail yok — HİÇBİR önizleme çalışmaz";; mtp) warn "mtp:/ yok — telefon dosyaları Dolphin'de açılmaz";; sftp) warn "sftp:/ yok — Dolphin'den SSH sunucusuna bağlanılamaz";; smb) warn "smb:/ yok — Windows paylaşımları açılmaz";; *) warn "KIO $k yok";; esac; }; done

sec "4. Resim biçimleri (Qt / GTK)"
QIF=/opt/qt6/plugins/imageformats; [ -d $QIF ] || QIF=$PL/imageformats
for f in webp avif heif jxl tiff svg kimg_psd kimg_xcf kimg_ora kimg_raw; do
  anyf $QIF/*$f* $PL/imageformats/*$f* && ok "Qt $f" || warn "Qt $f biçimi yok"; done
GDK=$(ls -d /usr/lib/gdk-pixbuf-2.0/2.10.0/loaders 2>/dev/null)
for f in svg webp avif heif jxl; do ls $GDK/*$f* >/dev/null 2>&1 && ok "GTK $f" || warn "GTK $f yükleyici yok"; done

sec "5. Fontlar (glif kapsamı)"
chk() { local n; n=$(fc-list ":charset=$1" family 2>/dev/null | head -1); [ -n "$n" ] && ok "$2 ($n)" || $3 "$2 glifi yok (U+$1) — kutu görünür"; }
chk 30FB "CJK/ayraç ・" fail; chk 4E2D "Çince 中" warn; chk 3042 "Japonca あ" warn; chk AC00 "Korece 가" warn
chk 0627 "Arapça ا" warn; chk 05D0 "İbranice א" warn; chk 0905 "Devanagari अ" warn; chk 0E01 "Tayca ก" warn
chk 0410 "Kiril А" fail; chk 03A9 "Yunanca Ω" fail; chk 2192 "ok →" fail; chk 1F600 "emoji 😀" fail; chk 2603 "sembol ☃" warn; chk 1D400 "matematik 𝐀" warn
chk 011F "Türkçe ğ" fail; chk 0130 "Türkçe İ" fail
for g in sans-serif serif monospace emoji; do ok "fc-match $g → $(fc-match -f '%{family[0]}' $g)"; done

sec "6. Video / donanım hızlandırma"
have ffmpeg && { for c in h264 hevc av1 vp9; do timeout 10 ffmpeg -hide_banner -decoders 2>/dev/null | grep -q " $c " && ok "ffmpeg $c çözücü" || warn "ffmpeg $c çözücü yok"; done; } || warn "ffmpeg yok"
ls /usr/lib/dri/*_drv_video.so >/dev/null 2>&1 && ok "VA-API sürücüsü: $(ls /usr/lib/dri/*_drv_video.so | xargs -n1 basename | tr '\n' ' ')" || warn "VA-API sürücüsü yok (video donanım çözme yok)"
nvidia-smi >/dev/null 2>&1 && { ls /usr/lib/dri/nvidia_drv_video.so >/dev/null 2>&1 && ok "nvidia-vaapi-driver" || warn "NVIDIA var ama nvidia-vaapi-driver yok — tarayıcı videoları CPU'da çözülür"; }
anyf /usr/share/vulkan/icd.d/*.json /etc/vulkan/icd.d/*.json && ok "Vulkan ICD: $(ls /usr/share/vulkan/icd.d/ /etc/vulkan/icd.d/ 2>/dev/null | grep json | tr '\n' ' ')" || fail "Vulkan ICD yok"
have gst-inspect-1.0 && { for e in playbin x264enc vaapih264dec nvh264dec avdec_h264 pipewiresrc; do timeout 10 gst-inspect-1.0 $e >/dev/null 2>&1 && ok "gst $e" || warn "gst $e yok"; done; }

sec "7. Masaüstü entegrasyonu"
[ -s /etc/hostname ] && ok "static hostname: $(cat /etc/hostname)" || fail "/etc/hostname yok — hostname DHCP'den geliyor, ICE/X oturum hataları"
for i in FileChooser ScreenCast Screenshot Settings OpenURI Secret Notification Inhibit Background GlobalShortcuts RemoteDesktop; do
  timeout 5 busctl --user introspect org.freedesktop.portal.Desktop /org/freedesktop/portal/desktop 2>/dev/null | grep -q "org.freedesktop.portal.$i" && ok "portal $i" || warn "portal $i yok"; done
pgrep -f polkit-kde-authentication-agent >/dev/null && ok "polkit ajanı" || fail "polkit ajanı çalışmıyor (yetki pencereleri açılmaz)"
for m in text/html x-scheme-handler/http x-scheme-handler/https application/pdf image/png image/jpeg video/mp4 audio/mpeg inode/directory text/plain application/zip x-scheme-handler/mailto; do
  d=$(timeout 5 xdg-mime query default $m 2>/dev/null); [ -n "$d" ] && ok "$m → $d" || warn "$m için varsayılan uygulama yok"; done
for exe in application/x-ms-dos-executable application/efi application/x-msdownload; do
  d=$(timeout 5 xdg-mime query default $exe 2>/dev/null); [ -n "$d" ] && warn "$exe → $d (EFI/EXE tıklanınca çalıştırılmaya çalışılabilir)"; done
bad=0; for f in /usr/share/applications/*.desktop ~/.local/share/applications/*.desktop; do
  [ -f "$f" ] || continue; grep -q '^NoDisplay=true' "$f" && continue
  e=$(sed -n 's/^Exec=//p' "$f" | head -1 | awk '{print $1}' | tr -d '"'); [ -z "$e" ] && continue
  case $e in env|/usr/bin/env|flatpak|/usr/bin/flatpak) continue;; esac
  have "$e" || [ -x "$e" ] || { warn "bozuk kısayol: $(basename "$f") → $e yok"; bad=1; }; done; [ $bad = 0 ] && ok "menü kısayollarının hepsi çalıştırılabilir"
[ -d /usr/share/hunspell ] && ls /usr/share/hunspell/tr_TR.dic >/dev/null 2>&1 && ok "Türkçe yazım denetimi sözlüğü" || warn "Türkçe hunspell sözlüğü yok"
timeout 20 flatpak list --runtime --columns=application 2>/dev/null | grep -q 'org.gtk.Gtk3theme.Breeze' && ok "Flatpak Breeze GTK teması" || warn "Flatpak GTK uygulamaları Breeze temasını alamaz (org.gtk.Gtk3theme.Breeze yok)"

sec "8. Dosya sistemleri ve diskler"
for fs in exfat ntfs3 vfat btrfs xfs f2fs; do grep -qw $fs /proc/filesystems || modinfo $fs >/dev/null 2>&1 && ok "çekirdek $fs" || warn "çekirdek $fs desteği yok"; done
for t in mkfs.exfat mkfs.vfat mkfs.ntfs mkfs.btrfs fsck.exfat ntfs-3g smartctl nvme; do have $t && ok "$t" || warn "$t yok"; done

sec "9. Eksik kütüphane (ldd) — eklenti dizinleri"
n=0; for f in $PL/kf6/*/*.so $PL/*/*.so /usr/lib/spa-0.2/*/*.so /usr/lib/pipewire-0.3/*.so /usr/lib/gstreamer-1.0/*.so; do
  [ -f "$f" ] || continue; m=$(ldd "$f" 2>/dev/null | grep 'not found' | awk '{print $1}' | tr '\n' ' ')
  [ -n "$m" ] && { warn "$(basename "$f"): $m"; n=$((n+1)); }; done; [ $n = 0 ] && ok "eklentilerde eksik kütüphane yok"

sec "10. Açılış günlüğünden ipuçları"
journalctl -b -q --no-pager 2>/dev/null > /tmp/.nht-j.$$ || true
grep -qiE 'module "[^"]+" is not installed' /tmp/.nht-j.$$ && grep -oiE 'module "[^"]+" is not installed' /tmp/.nht-j.$$ | sort -u | head -8 | while read -r l; do warn "QML: $l"; done
grep -oE 'Direct firmware load for [^ ]+ failed' /tmp/.nht-j.$$ | sort -u | head -8 | while read -r l; do warn "firmware: $l"; done
grep -oE 'failed to get preview for' /tmp/.nht-j.$$ | head -1 | grep -q . && warn "bu açılışta önizleme hataları vardı (eklenti sonradan kurulduysa normal)"
grep -oE "Could not register app ID: App info not found for '[^']+'" /tmp/.nht-j.$$ | sort -u | head -5 | while read -r l; do warn "portal: $l"; done
c=$(grep -c 'segfault' /tmp/.nht-j.$$); [ "$c" -gt 0 ] && warn "$c segfault kaydı" || ok "segfault yok"
rm -f /tmp/.nht-j.$$
f=$(systemctl --failed --no-legend 2>/dev/null | wc -l); fu=$(systemctl --user --failed --no-legend 2>/dev/null | wc -l)
[ $((f+fu)) = 0 ] && ok "başarısız servis yok" || warn "başarısız servis: sistem $f, kullanıcı $fu — $(systemctl --failed --no-legend --plain 2>/dev/null | awk '{print $1}' | tr '\n' ' ') $(systemctl --user --failed --no-legend --plain 2>/dev/null | awk '{print $1}' | tr '\n' ' ')"

sec "11. Donanım sürücüsü olmayan aygıtlar"
for d in /sys/bus/pci/devices/*; do [ -e $d/driver ] && continue; c=$(cat $d/class); case $c in 0x0604*|0x0600*|0x0601*|0x0b4*|0x0880*) continue;; esac
  warn "PCI $(basename $d) sınıf $c ($(cat $d/vendor):$(cat $d/device)) sürücüsüz"; done
for d in /sys/bus/usb/devices/*:*; do [ -e $d/driver ] && continue; [ -f $d/bInterfaceClass ] || continue
  p=${d%%:*}; warn "USB $(cat $p/idVendor 2>/dev/null):$(cat $p/idProduct 2>/dev/null) $(cat $p/product 2>/dev/null) arayüz $(basename $d) sınıf $(cat $d/bInterfaceClass) sürücüsüz"; done

sec "12. Temel araçlar"
for t in ssh scp lspci lsusb nano htop wl-copy 7z unrar unzip zip curl wget git rsync glxinfo eglinfo vulkaninfo xdg-open fwupdmgr powerprofilesctl kdeconnect-cli; do have $t && ok "$t" || warn "$t yok"; done

printf '\n== ÖZET: %d HATA, %d UYARI, %d OK — rapor: %s\n' $F $W $P "$OUT"
