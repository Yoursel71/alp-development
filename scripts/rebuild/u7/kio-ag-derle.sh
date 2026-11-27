#!/usr/bin/env bash
# u7: Dolphin'de SFTP ve telefon (MTP). libssh 0.11.5 + libmtp 1.1.23 (imzalar doğrulandı) + kio-extras 26.04.3 (sftp, mtp).
# Kütüphaneler önce bu bilgisayara kurulur (kio-extras onlara karşı derlenir), her şey ayrıca stage-u7'ye konur.
set -euo pipefail
K=$HOME/alpbahos-r53/kaynak-u7; B=$K/build; ST=$HOME/alpbahos-r53/stage-u7; J=$(nproc)
rm -rf "$B" "$ST"; mkdir -p "$B" "$ST"; cd "$B"
echo "== libssh"; tar xf $K/libssh-0.11.5.tar.xz; cmake -S libssh-0.11.5 -B ssh -G Ninja -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_BUILD_TYPE=Release \
  -DWITH_GSSAPI=OFF -DWITH_EXAMPLES=OFF -DUNIT_TESTING=OFF -DCMAKE_INSTALL_LIBDIR=lib >/dev/null
ninja -C ssh >/dev/null; DESTDIR=$ST ninja -C ssh install >/dev/null; sudo ninja -C ssh install >/dev/null
echo "== libmtp"; tar xf $K/libmtp-1.1.23.tar.gz; cd libmtp-1.1.23
./configure --prefix=/usr --disable-static --with-udev=/usr/lib/udev >/dev/null; make -j$J >/dev/null
make install DESTDIR=$ST >/dev/null; sudo make install >/dev/null; cd "$B"
sudo ldconfig
echo "== kio-extras (sftp + mtp)"; tar xf $K/kio-extras-26.04.3.tar.xz
cmake -S kio-extras-26.04.3 -B kx -G Ninja -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=OFF \
  -DWITH_LIBPROXY=OFF -DBUILD_KCMS=OFF -DBUILD_ACTIVITIES=OFF -DCMAKE_PREFIX_PATH=/opt/qt6 -DQT_MAJOR_VERSION=6 2>&1 | grep -i -E "not found|NOT FOUND|sftp|mtp|smb" | head -20
ninja -C kx >/dev/null; DESTDIR=$B/kx-dest ninja -C kx install >/dev/null
find $B/kx-dest -name "*.so" | grep -E "kio/(sftp|mtp|kio_sftp|kio_mtp)|kiod" ; echo bitti
