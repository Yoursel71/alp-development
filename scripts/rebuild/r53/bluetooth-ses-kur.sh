#!/usr/bin/env bash
# alpbahOS r52: PipeWire Bluetooth ses eklentisi (A2DP) yok -> hoparlör bağlanmıyor
# ("a2dp-sink profile connect failed: Protocol not available").
# Bu betik SBC codec'ini ve PipeWire 1.6.8'in bluez5 eklentisini derleyip kurar.
set -euo pipefail
D=/tmp/claude-1000/-home-yrslf/fb60e954-79e2-4392-ab4f-ebe1990ba2d1/scratchpad/bt.j6x0
LOG=$HOME/alpbahos-test-log/bluetooth-ses-kur.log
exec > >(tee "$LOG") 2>&1
export SUDO_ASKPASS=/usr/bin/ksshaskpass
sudo() { command sudo -A "$@"; }
sudo true   # şifre penceresi bir kez açılır
cd "$D"

echo "== 1/3 SBC codec"
cd sbc-2.0
[ -f sbc/.libs/libsbc.so ] || ./configure --prefix=/usr --libdir=/usr/lib --disable-static --disable-tester --disable-tools
[ -f sbc/.libs/libsbc.so ] || make -j"$(nproc)"
sudo make install
sudo ldconfig
cd "$D"

echo "== 2/3 PipeWire 1.6.8 bluez5 eklentisi"
[ -d pipewire-1.6.8/build ] || tar xzf pipewire-1.6.8.tar.gz
cd pipewire-1.6.8
[ -d build ] || meson setup build --prefix=/usr --libdir=lib --buildtype=release \
  -Dauto_features=disabled -Dspa-plugins=enabled -Ddbus=enabled \
  -Dbluez5=enabled -Dbluez5-backend-hsp-native=enabled \
  -Dbluez5-backend-hfp-native=enabled -Dbluez5-codec-opus=disabled \
  -Dsession-managers=[] -Dexamples=disabled -Dtests=disabled -Dman=disabled -Ddocs=disabled
ninja -C build $(ninja -C build -t targets all | grep -E '^spa/plugins/bluez5/[^/]+\.so:' | cut -d: -f1)
sudo install -d /usr/lib/spa-0.2/bluez5
sudo install -m 755 build/spa/plugins/bluez5/*.so /usr/lib/spa-0.2/bluez5/
ls /usr/lib/spa-0.2/bluez5

echo "== 3/3 ses servislerini yeniden başlat"
systemctl --user restart wireplumber pipewire pipewire-pulse
sleep 3
wpctl status | sed -n '/Audio/,/Video/p' | head -20
echo "TAMAM: hoparlörü Bluetooth menüsünden yeniden bağla."
