#!/usr/bin/env python3
"""R53 sistem güncellemesi taslağı (2026.11.26.1, sequence 2). İMZASIZ: manifest.json.sig gerçek anahtarla atılmalı.

Güncelleyicinin izin verdiği yollar: usr/, etc/xdg/, etc/alpbahos-updates.json. Bu yüzden /etc/bashrc, /etc/skel,
/etc/default/useradd, /etc/ssh ve Calamares ayarları güncellemeyle gelmez (yalnız ISO).
Önceki güncellemenin (2026.11.25.1) dosyaları da listede kalır: onu almamış sistemler ikisini birden alır.
"""
import hashlib, json, os, tarfile
from pathlib import Path

STAGE = Path('/home/yrslf/alpbahos-r53/stage-r53')
OLD = Path('/mnt/hdd/alpbahos-fixes-20261125/update-payloads/manifest.json')
OUT = Path('/home/yrslf/alpbahos-r53/guncelleme-r53')
URL = 'https://github.com/Yoursel71/alpbahOS/releases/download/system-updates-v1/'
SKIP = ('usr/include/', 'usr/lib/pkgconfig/', 'usr/share/man/', 'usr/share/doc/', 'usr/lib/libsbc.la')

def allowed(p):
    return p.startswith('usr/') or p.startswith('etc/xdg/')

def main():
    OUT.mkdir(parents=True, exist_ok=True)
    files = []
    tar_path = OUT / 'r53.tar.gz'
    with tarfile.open(tar_path, 'w:gz') as tar:
        for f in sorted(STAGE.rglob('*')):
            rel = f.relative_to(STAGE).as_posix()
            if f.is_dir() or not allowed(rel):
                continue
            if rel.startswith(SKIP) or f.is_symlink():  # the updater refuses symlinked targets; dev links stay ISO-only
                continue
            src = f
            data = src.read_bytes()
            mode = 0o755 if os.access(src, os.X_OK) and not rel.endswith(('.ttc', '.png', '.conf', '.jsonc', '.txt', '.md')) else 0o644
            info = tarfile.TarInfo(rel); info.size = len(data); info.mode = mode
            import io; tar.addfile(info, io.BytesIO(data))
            files.append({'path': rel, 'mode': mode, 'size': len(data), 'sha256': hashlib.sha256(data).hexdigest()})
    old = json.loads(OLD.read_text())
    new_paths = {f['path'] for f in files}
    merged = [f for f in old['files'] if f['path'] not in new_paths] + files
    manifest = {
        'schema': 1, 'sequence': 2, 'version': '2026.11.26.1', 'valid_until': '2027-11-26',
        'changes': old['changes'] + [
            'Resim, belge ve klasör önizlemeleri (Dolphin ve duvar kâğıdı listesi)',
            'Bluetooth ses: hoparlör ve kulaklık bağlanır (PipeWire bluez5 + SBC)',
            'Çince/Japonca/Korece yazı tipi (Discord gibi uygulamalarda kutu karakterler gider)',
            'Ucuz USB Bluetooth adaptörlerinin kopmasına karşı ayar',
            'fastfetch alpbahOS logosu, 1920x1080 keskin duvar kâğıtları',
            'ssh, scp, lspci, lsusb, nano, htop, exFAT araçları; ble.sh (bash önerileri)',
        ],
        'files': merged,
        'remove': old.get('remove', []),
        'artifacts': old['artifacts'] + [{'url': URL + 'r53.tar.gz', 'sha256': hashlib.sha256(tar_path.read_bytes()).hexdigest()}],
    }
    (OUT / 'manifest.json').write_text(json.dumps(manifest, ensure_ascii=False, indent=1) + '\n')
    print(f'{len(files)} yeni dosya, toplam {len(merged)} dosya; r53.tar.gz {tar_path.stat().st_size // 1048576} MB')

main()
