#!/usr/bin/env bash
# alpbahOS ISO respin (D192): take the last release ISO, apply the published signed system updates to its root
# file system (LiveOS/squashfs.img, which is also what Calamares copies to the disk), and write a new ISO with the
# same boot records (xorriso -boot_image any replay keeps El Torito BIOS/UEFI, the MBR and the appended EFI
# partition, and the volume id the live initramfs looks for). No rebuild, no chroot, nothing outside WORK and OUT.
#
#   sudo iso-yenile.sh <old.iso> <new.iso> <payload-dir-with-manifest>
#
# payload dir: manifest.json, manifest.json.sig and every archive the manifest lists (as make-update.py leaves them).
# Runs at low priority (nice/ionice): it is a long, CPU- and disk-heavy job.
set -euo pipefail
export LC_ALL=C
OLD=$1; NEW=$2; PAY=$3
WORK=${WORK:-/mnt/hdd/iso-yenile-work}
[ "$(id -u)" = 0 ] || { echo "root gerekli (sudo)" >&2; exit 1; }
[ -f "$OLD" ] && [ -f "$PAY/manifest.json" ] && [ -f "$PAY/manifest.json.sig" ] || { echo "girdi eksik" >&2; exit 1; }
[ ! -e "$NEW" ] || { echo "$NEW zaten var; üzerine yazılmaz" >&2; exit 1; }
[ ! -e "$WORK" ] || { echo "$WORK zaten var (önceki çalışma?); bakıp silin" >&2; exit 1; }
FREE=$(df -BG --output=avail "$(dirname "$WORK")" | tail -1 | tr -dc '0-9')
[ "$FREE" -ge 40 ] || { echo "$(dirname "$WORK") altında yalnız ${FREE} GiB boş (40 gerekli)" >&2; exit 1; }

MNT=$WORK/eski; ROOT=$WORK/kok; SFS=$WORK/squashfs.img
cleanup() {
    mountpoint -q "$MNT" && umount "$MNT" || true
    rm -rf "$ROOT"
}
trap cleanup EXIT
trap 'echo "HATA: satır $LINENO" >&2' ERR
mkdir -p "$MNT"
NICE="nice -n 19 ionice -c 3"

echo "== 1/5 eski ISO açılıyor: $OLD"
mount -o loop,ro "$OLD" "$MNT"
VOLID=$(xorriso -indev "$OLD" -pvd_info 2>/dev/null | sed -n 's/^Volume Id *: *//p')
echo "   etiket: $VOLID"

echo "== 2/5 kök dosya sistemi çıkarılıyor (uzun sürer)"
$NICE unsquashfs -q -n -d "$ROOT" "$MNT/LiveOS/squashfs.img"
[ "$(stat -c %u "$ROOT")" = 0 ] || chown 0:0 "$ROOT"   # INSTALL-UID-01: the top directory belongs to root
umount "$MNT"

echo "== 3/5 güncellemeler uygulanıyor"
before=$(cat "$ROOT/var/lib/alpbahos-updates/state.json" 2>/dev/null || echo yok)
$NICE python3 "$ROOT/usr/lib/alpbahos-updates/system-update.py" --root "$ROOT" --manifest "$PAY/manifest.json" \
    --payload-dir "$PAY" --yes
$NICE python3 "$ROOT/usr/lib/alpbahos-updates/system-update.py" --root "$ROOT" --manifest "$PAY/manifest.json" \
    --payload-dir "$PAY" --yes | grep -q "Sistem güncel" || { echo "ikinci çalıştırma 'Sistem güncel' demedi" >&2; exit 1; }
echo "   önce: $before"
echo "   sonra: $(cat "$ROOT/var/lib/alpbahos-updates/state.json")"
rm -rf "$ROOT/var/lib/alpbahos-updates/transactions"   # rollback copies of the old files: not needed in an image

echo "== 4/5 squashfs yeniden paketleniyor (zstd 15, 1M; R53 ayarları)"
$NICE mksquashfs "$ROOT" "$SFS" -comp zstd -Xcompression-level 15 -b 1M -noappend -no-progress -processors 4 \
    -xattrs-exclude '^security\.selinux$' >/dev/null
rm -rf "$ROOT"

echo "== 5/5 yeni ISO yazılıyor (önyükleme kayıtları aynen)"
$NICE xorriso -indev "$OLD" -outdev "$NEW" -boot_image any replay \
    -map "$SFS" /LiveOS/squashfs.img -commit 2>&1 | grep -E "Writing|completed|FAILURE|SORRY" || true
rm -f "$SFS"
[ "$(xorriso -indev "$NEW" -pvd_info 2>/dev/null | sed -n 's/^Volume Id *: *//p')" = "$VOLID" ] || { echo "etiket değişti" >&2; exit 1; }
xorriso -indev "$NEW" -report_el_torito plain 2>&1 | grep -E "El Torito boot img|MBR partition " || true
( cd "$(dirname "$NEW")" && sha256sum "$(basename "$NEW")" > "$(basename "$NEW").sha256" )
rmdir "$MNT" 2>/dev/null; rmdir "$WORK" 2>/dev/null || true
echo "TAMAM: $NEW ($(du -h "$NEW" | cut -f1))"
