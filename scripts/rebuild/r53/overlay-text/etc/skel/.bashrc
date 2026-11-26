# ~/.bashrc — your settings go below. alpbahOS defaults come from /etc/bashrc.
[ -f /etc/bashrc ] && . /etc/bashrc
if [ -d ~/.bashrc.d ]; then for rc in ~/.bashrc.d/*.sh; do [ -f "$rc" ] && . "$rc"; done; unset rc; fi
# ble.sh must attach last.
[[ ${BLE_VERSION-} ]] && ble-attach
