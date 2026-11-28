#!/usr/bin/env bash
# SMB-01: KDSoap 2.3.0 (KDAB, GPG ok, sha256 d2184951...) + kdsoap-ws-discovery-client 0.4.0 (KDE, GPG Jonathan Riddell,
# sha256 2cd247c0...), Qt6, then kio-extras 26.04.3 with smb. Libraries go to this PC and to stage-kdsoap.
set -euo pipefail
K=$HOME/alpbahos-r53/kaynak-smb; B=$K/kd; ST=$HOME/alpbahos-r53/stage-kdsoap
rm -rf "$B" "$ST"; mkdir -p "$B" "$ST"; cd "$B"
tar xf $K/kdsoap-2.3.0.tar.gz
cmake -S kdsoap-2.3.0 -B ks -G Ninja -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_BUILD_TYPE=Release \
  -DKDSoap_QT6=ON -DKDSoap_EXAMPLES=OFF -DKDSoap_TESTS=OFF -DCMAKE_PREFIX_PATH=/opt/qt6 > ks.cmake.log 2>&1
ninja -C ks -j4 > ks.ninja.log 2>&1
DESTDIR=$ST ninja -C ks install > /dev/null; sudo ninja -C ks install > /dev/null
tar xf $K/kdsoap-ws-discovery-client-0.4.0.tar.xz
cmake -S kdsoap-ws-discovery-client-0.4.0 -B ws -G Ninja -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_INSTALL_LIBDIR=lib \
  -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=OFF -DQT_MAJOR_VERSION=6 -DCMAKE_PREFIX_PATH=/opt/qt6 > ws.cmake.log 2>&1
ninja -C ws -j4 > ws.ninja.log 2>&1
DESTDIR=$ST ninja -C ws install > /dev/null; sudo ninja -C ws install > /dev/null
sudo ldconfig 2>/dev/null
find $ST -name '*.so*' | sort
echo KDSOAP_BITTI
