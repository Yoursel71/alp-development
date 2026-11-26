#!/bin/bash
# alpbahOS R53 tanıtım videosu: sade kurgu (başlık kartı, bölüm etiketi, yumuşak geçişler; efekt/SFX yok).
set -euo pipefail
FF=/home/yrslf/araclar/ffmpeg/bin/ffmpeg
V=/home/yrslf/alpbahos-r53/videolar
K=$V/kurgu; rm -rf "$K"; mkdir -p "$K"
I1=/home/yrslf/alpbahos-r53/bench/lfs13-logs/iso-beta-0.9/r53b/I1
FONT=/usr/share/fonts/inter/InterVariable.ttf
BG=0x07131c
W=1920; H=1080
# 1280x800 kaynak -> 1728x1080, lacivert zemin ortasında
FIT="scale=1600:1000:flags=lanczos,pad=$W:$H:(ow-iw)/2:0:color=$BG,fps=30,format=yuv420p,setsar=1"
KFIT="scale=$W:$H:flags=lanczos,fps=30,format=yuv420p,setsar=1"
etiket() { local t=${1//:/\\:}  # sol altta küçük bölüm etiketi (: kaçışlı)
  printf "drawbox=x=0:y=ih-64:w=iw:h=64:color=0x07131c@0.0:t=fill,drawtext=fontfile=%s:text='%s':x=160:y=h-58:fontsize=32:fontcolor=0xeef7fa" "$FONT" "$t"; }
n=0
klip() { # klip <kaynak> <başla> <süre> <etiket> [hız]
  local src=$1 ss=$2 d=$3 lab=$4 hiz=${5:-1}; n=$((n+1)); local out=$K/$(printf %02d $n).mp4
  $FF -v error -y -ss "$ss" -t "$(echo "$d*$hiz" | bc -l)" -i "$src" \
    -vf "setpts=PTS/$hiz,$FIT,$(etiket "$lab"),fade=t=in:st=0:d=0.4,fade=t=out:st=$(echo "$d-0.4" | bc -l):d=0.4" \
    -an -c:v libx264 -preset medium -crf 18 "$out"
  echo "$out"; }
kart() { # kart <çıktı> <süre> <üst> <alt> ; zemin: açılıştaki parlayan logo karesi
  local out=$K/$1 d=$2; n=$((n+1))
  $FF -v error -y -loop 1 -t "$d" -i /usr/share/wallpapers/alpbahOS-Brand/contents/images/1920x1080.png -vf "$KFIT,drawtext=fontfile=$FONT:text='$3':x=(w-tw)/2:y=h*0.72:fontsize=64:fontcolor=0xeef7fa,drawtext=fontfile=$FONT:text='$4':x=(w-tw)/2:y=h*0.72+92:fontsize=34:fontcolor=0x52d5f1,fade=t=in:st=0:d=0.6,fade=t=out:st=$(echo "$d-0.6" | bc -l):d=0.6" \
    -c:v libx264 -preset medium -crf 18 -r 30 "$out"
  echo "$out"; }
slayt() { # slayt <ppm> <süre> <etiket>
  local src=$1 d=$2 lab=$3; n=$((n+1)); local out=$K/$(printf %02d $n).mp4
  $FF -v error -y -loop 1 -t "$d" -i "$src" -vf "$FIT,$(etiket "$lab"),fade=t=in:st=0:d=0.3,fade=t=out:st=$(echo "$d-0.3" | bc -l):d=0.3" \
    -c:v libx264 -preset medium -crf 18 -r 30 "$out"
  echo "$out"; }

{
kart 00-baslik.mp4 4 "alpbahOS 0.9 Beta" "Okullar ve Windows’tan gelenler için Türkçe Linux"
klip "$V/r53b-acilis.mp4" 0 13 "Açılış"
klip "$V/r53b-acilis.mp4" 15 4 "Giriş ekranı"
klip "$V/r53b-acilis.mp4" 84.5 13 "İlk giriş ve Hoş Geldin"
klip "$V/r53b-tur.mp4" 0 7 "Başlat menüsü"
klip "$V/r53b-tur.mp4" 23 15 "Terminal: fastfetch ve alp paket yöneticisi"
klip "$V/r53b-tur.mp4" 53 10 "Dosya önizlemeleri"
klip "$V/r53b-tur.mp4" 83 7 "Renk düzenleri"
klip "$V/r53b-tur.mp4" 104 7 "Sistem bilgisi"
slayt "$I1/i-04-users.ppm" 2.6 "Kurulum: kullanıcı ve bilgisayar adı"
slayt "$I1/i-05b-drivers.ppm" 2.6 "Kurulum: sürücüler"
slayt "$I1/i-06-summary.ppm" 2.6 "Kurulum: özet"
slayt "$I1/i-08-running.ppm" 2.6 "Kurulum: dosyalar kopyalanıyor"
slayt "$I1/i-09-done.ppm" 2.6 "Kurulum tamamlandı"
kart 99-son.mp4 4.5 "github.com/Yoursel71/alpbahOS" "Beta test sürümü • GPL-3.0"
} > "$K/liste.raw"
grep -v zemin "$K/liste.raw" | sed "s#^#file '#; s#\$#'#" > "$K/liste.txt"
$FF -v error -y -f concat -safe 0 -i "$K/liste.txt" -c copy "$V/alpbahos-r53-tanitim-1080p.mp4"
$FF -v error -y -i "$V/alpbahos-r53-tanitim-1080p.mp4" -vf scale=1280:720:flags=lanczos -c:v libx264 -preset slow -crf 26 -movflags +faststart "$V/alpbahos-r53-tanitim-720p.mp4"
$FF -v error -y -ss 2 -i "$V/alpbahos-r53-tanitim-1080p.mp4" -frames:v 1 -q:v 3 "$V/alpbahos-r53-tanitim-kapak.jpg"
ls -la "$V"/alpbahos-r53-tanitim*
