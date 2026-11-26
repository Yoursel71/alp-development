#!/usr/bin/env bash
# r53: eksik temel araçları derler ve r53 katmanına (stage-r53) koyar. sudo GEREKMEZ, sisteme bir şey kurmaz.
# exfatprogs (mkfs/fsck.exfat), pciutils (lspci), usbutils (lsusb), nano, htop, OpenSSH (ssh/scp/sftp/ssh-keygen).
set -euo pipefail
D=/tmp/claude-1000/-home-yrslf/fb60e954-79e2-4392-ab4f-ebe1990ba2d1/scratchpad/tools.TaTp
T=$D/dest
S=$HOME/alpbahos-r53/stage-r53
LOG=$HOME/alpbahos-r53/araclari-derle.log
exec > >(tee "$LOG") 2>&1
J=$(nproc)
rm -rf "$T"; mkdir -p "$T"
cd "$D"
x() { rm -rf "$1"; tar xf "$1".tar.* ; cd "$1"; }

echo "== exfatprogs"; x exfatprogs-1.2.9
./configure --prefix=/usr --sbindir=/usr/sbin >/dev/null && make -j$J >/dev/null && make install DESTDIR=$T >/dev/null; cd "$D"

echo "== pciutils"; x pciutils-3.14.0
make -j$J PREFIX=/usr SHAREDIR=/usr/share/hwdata SHARED=yes LIBDIR=/usr/lib SBINDIR=/usr/sbin >/dev/null
make PREFIX=/usr SHAREDIR=/usr/share/hwdata SHARED=yes LIBDIR=/usr/lib SBINDIR=/usr/sbin DESTDIR=$T install install-lib >/dev/null; cd "$D"

echo "== usbutils"; x usbutils-018
if [ -f meson.build ]; then meson setup build --prefix=/usr >/dev/null && ninja -C build >/dev/null && DESTDIR=$T ninja -C build install >/dev/null
else ./configure --prefix=/usr >/dev/null && make -j$J >/dev/null && make install DESTDIR=$T >/dev/null; fi; cd "$D"

echo "== nano"; x nano-8.4
./configure --prefix=/usr --sysconfdir=/etc --enable-utf8 >/dev/null && make -j$J >/dev/null && make install DESTDIR=$T >/dev/null
install -Dm644 doc/sample.nanorc "$T/etc/nanorc"; cd "$D"

echo "== htop"; x htop-3.4.1
./configure --prefix=/usr --enable-unicode >/dev/null && make -j$J >/dev/null && make install DESTDIR=$T >/dev/null; cd "$D"

echo "== openssh (yalnız istemci araçları + sshd ikilisi; servis etkinleştirilmez)"; x openssh-10.6p2
./configure --prefix=/usr --sysconfdir=/etc/ssh --with-privsep-path=/var/lib/sshd --with-default-path=/usr/bin \
  --with-superuser-path=/usr/sbin:/usr/bin --with-pid-dir=/run >/dev/null
make -j$J >/dev/null
make install-nokeys DESTDIR=$T >/dev/null; cd "$D"

echo "== sonuç"
rm -rf "$T"/usr/share/man/man*/*.gz 2>/dev/null || true
for b in usr/sbin/mkfs.exfat usr/sbin/fsck.exfat usr/bin/lspci usr/bin/lsusb usr/bin/nano usr/bin/htop usr/bin/ssh usr/bin/scp usr/bin/ssh-keygen; do
  [ -x "$T/$b" ] && echo "OK  /$b" || { echo "YOK /$b"; exit 1; }
done
rsync -a "$T"/ "$S"/
echo "TAMAM: araçlar stage-r53'e kondu."
