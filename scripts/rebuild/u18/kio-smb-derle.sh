#!/usr/bin/env bash
# SMB-01: kio-extras 26.04.3 (same source as KIO-NET-01, sha256 in kaynak-u7/kio.sha256) rebuilt against libsmbclient 0.8.1.
set -euo pipefail
K=$HOME/alpbahos-r53/kaynak-u7; B=$HOME/alpbahos-r53/kaynak-smb/kx
cd $K && sha256sum -c kio.sha256
rm -rf "$B"; mkdir -p "$B"; cd "$B"; tar xf $K/kio-extras-26.04.3.tar.xz
cmake -S kio-extras-26.04.3 -B kx -G Ninja -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=OFF \
  -DWITH_LIBPROXY=OFF -DBUILD_KCMS=OFF -DBUILD_ACTIVITIES=OFF -DCMAKE_PREFIX_PATH=/opt/qt6 -DQT_MAJOR_VERSION=6 > cmake.log 2>&1
grep -i -E "smbclient|samba|smb" cmake.log | head || true
ninja -C kx -j4 > ninja.log 2>&1
DESTDIR=$B/dest ninja -C kx install > install.log 2>&1
find $B/dest -name '*smb*' ; echo KIO_SMB_BITTI
