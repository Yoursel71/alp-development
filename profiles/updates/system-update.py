#!/usr/bin/env python3
"""Signed, transactional alpbahOS system overlays. Does not replace alp's recipe engine."""
import argparse
import contextlib
import datetime
import hashlib
import importlib.util
import json
import os
from pathlib import Path, PurePosixPath
import shutil
import subprocess
import sys
import tarfile
import tempfile
import time
import urllib.parse
import urllib.request

CHANNEL = 'https://github.com/Yoursel71/alpbahOS/releases/download/system-updates-v1/manifest.json'
STATE = 'var/lib/alpbahos-updates'
KEY = 'usr/share/alpbahos-updates/update-key.pem'
MAX_BYTES = 2 * 1024**3


def atomic(path, data, mode=0o644):
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, temporary = tempfile.mkstemp(prefix='.alp-update-', dir=path.parent)
    try:
        with os.fdopen(fd, 'wb') as stream:
            stream.write(data)
            stream.flush()
            os.fsync(stream.fileno())
        os.chmod(temporary, mode)
        os.replace(temporary, path)
        directory = os.open(path.parent, os.O_RDONLY | os.O_DIRECTORY)
        try:
            os.fsync(directory)
        finally:
            os.close(directory)
    finally:
        Path(temporary).unlink(missing_ok=True)


def read_json(path, fallback=None):
    return json.loads(path.read_text()) if path.exists() else fallback


def safe_name(value):
    name = PurePosixPath(value)
    if not isinstance(value, str) or not value or name.is_absolute() or '..' in name.parts or '\\' in value or str(name) != value:
        raise ValueError('Güvensiz paket yolu: ' + repr(value))
    if not (value.startswith('usr/') or value.startswith('etc/xdg/') or value == 'etc/alpbahos-updates.json'):
        raise ValueError('Bu güncelleme konumu desteklenmiyor: ' + value)
    return value


def target(root, name):
    path = root / name
    if path.is_symlink() or not path.parent.resolve().is_relative_to(root):
        raise ValueError('Sembolik bağlantılı hedef reddedildi: ' + name)
    return path


def download(url, path, limit=MAX_BYTES):
    if urllib.parse.urlsplit(url).scheme != 'https':
        raise ValueError('Güncelleme adresi HTTPS olmalı')
    for attempt in range(3):
        try:
            request = urllib.request.Request(url, headers={'User-Agent': 'alpbahOS-System-Update/1'})
            with urllib.request.urlopen(request, timeout=60) as source, path.open('wb') as output:
                total = 0
                while chunk := source.read(1024 * 1024):
                    total += len(chunk)
                    if total > limit:
                        raise ValueError('Güncelleme boyut sınırı aşıldı')
                    output.write(chunk)
            return
        except OSError:
            if attempt == 2:
                raise
            time.sleep(2)


def verify_manifest(root, manifest, signature):
    key = root / KEY
    if key.is_symlink() or key.stat().st_uid != 0 or key.stat().st_mode & 0o022:
        raise ValueError('Güncelleme anahtarının sahibi/izinleri güvenli değil')
    subprocess.run(['openssl', 'pkeyutl', '-verify', '-rawin', '-pubin', '-inkey', str(key),
                    '-sigfile', str(signature), '-in', str(manifest)], check=True,
                   stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
    data = read_json(manifest)
    if data.get('schema') != 1 or type(data.get('sequence')) is not int or data['sequence'] < 1:
        raise ValueError('Geçersiz güncelleme manifesti')
    if datetime.date.fromisoformat(data['valid_until']) < datetime.datetime.now(datetime.timezone.utc).date():
        raise ValueError('Güncelleme manifestinin geçerlilik süresi dolmuş')
    names = set()
    size = 0
    for item in data['files']:
        name = safe_name(item['path'])
        if name in names or item['mode'] not in (0o644, 0o755) or type(item['size']) is not int or item['size'] < 0:
            raise ValueError('Geçersiz/tekrarlanan paket dosyası: ' + name)
        names.add(name)
        size += item['size']
    for name in data.get('remove', []):
        safe_name(name)
        if name in names:
            raise ValueError('Aynı dosya hem silinemez hem kurulamaz')
        names.add(name)
    if size > MAX_BYTES:
        raise ValueError('Açılmış paket boyutu fazla')
    return data


def installed_matches(root, item):
    """The file at item['path'] is already exactly what the manifest wants (content and mode)."""
    path = root / item['path']
    try:
        if path.is_symlink() or not path.is_file() or path.stat().st_mode & 0o777 != item['mode'] \
                or path.stat().st_size != item['size']:
            return False
        with path.open('rb') as stream:
            return hashlib.file_digest(stream, 'sha256').hexdigest() == item['sha256']
    except OSError:
        return False


def unpack(root, data, work, payload_dir=None):
    wanted = {item['path']: item for item in data['files']}
    staged = work / 'stage'
    staged.mkdir()
    found = set()
    for number, artifact in enumerate(data['artifacts']):
        # UPDATE-DELTA-01: an archive that lists its paths (signed with the manifest) is skipped when every one of
        # them is already installed as wanted, so a small fix no longer downloads every old archive again.
        listed = artifact.get('paths')
        if isinstance(listed, list) and listed and all(isinstance(p, str) and p in wanted and p not in found
                                                        for p in listed) \
                and all(installed_matches(root, wanted[p]) for p in listed):
            found.update(listed)
            continue
        archive = work / ('payload-' + str(number))
        if payload_dir:
            source = Path(payload_dir) / Path(urllib.parse.urlsplit(artifact['url']).path).name
            shutil.copyfile(source, archive)
        else:
            download(artifact['url'], archive)
        digest = hashlib.file_digest(archive.open('rb'), 'sha256').hexdigest()
        if digest != artifact['sha256']:
            raise ValueError('Paket SHA256 değeri uyuşmuyor')
        with tarfile.open(archive) as stream:
            for member in stream:
                if member.isdir():
                    continue
                name = safe_name(member.name)
                if not member.isfile() or name not in wanted or name in found:
                    raise ValueError('Beklenmeyen arşiv girdisi: ' + name)
                item = wanted[name]
                if member.size != item['size']:
                    raise ValueError('Dosya boyutu uyuşmuyor: ' + name)
                target(root, name)
                path = staged / name
                path.parent.mkdir(parents=True, exist_ok=True)
                digest = hashlib.sha256()
                with stream.extractfile(member) as source, path.open('wb') as output:
                    while chunk := source.read(1024 * 1024):
                        digest.update(chunk)
                        output.write(chunk)
                if digest.hexdigest() != item['sha256']:
                    raise ValueError('Dosya SHA256 değeri uyuşmuyor: ' + name)
                path.chmod(item['mode'])
                found.add(name)
    if found != set(wanted):
        raise ValueError('Paket dosyaları eksik')
    return staged


def alp_module(root):
    path = root / 'usr/lib/alp/alp.py'
    spec = importlib.util.spec_from_file_location('alp_update_engine', path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


def rollback(root, transaction):
    journal = read_json(transaction / 'journal.json')
    for item in reversed(journal['operations']):
        path = target(root, item['path'])
        if item['existed']:
            atomic(path, (transaction / item['backup']).read_bytes(), item['mode'])
        else:
            path.unlink(missing_ok=True)
    (root / STATE / 'pending.json').unlink(missing_ok=True)
    atomic(transaction / 'rolled-back', b'rollback completed\n', 0o600)


def apply(root, data, staged, manifest_digest):
    state_dir = root / STATE
    state_dir.mkdir(parents=True, exist_ok=True)
    engine = alp_module(root)
    paths = engine.Paths.resolve(str(root))
    with engine.DbLock(paths.lock_file):
        if engine.pending_journals(paths):
            raise ValueError('Önce yarım kalan alp işlemini alp recover ile düzeltin')
        pending = state_dir / 'pending.json'
        if pending.exists():
            raise ValueError('Yarım güncelleme var: alpbahos-update --recover')
        previous = read_json(state_dir / 'state.json', {})
        if data['sequence'] <= previous.get('sequence', 0):
            print('Sistem güncel:', previous.get('version', ''))
            return
        db = engine.load_db(paths)
        changed = {item['path'] for item in data['files']} | set(data.get('remove', []))
        for record in db['packages'].values():
            for field in ('files', 'config_files', 'symlinks'):
                if isinstance(record.get(field), list):
                    record[field] = [p for p in record[field] if p.lstrip('/') not in changed]
            for name in list(record.get('config_hashes', {})):
                if name.lstrip('/') in changed:
                    del record['config_hashes'][name]
        db['packages']['alpbahos-system-updates'] = {
            'name': 'alpbahos-system-updates', 'version': data['version'], 'method': 'lfs-base',
            'installed_by': 'alpbahos-update', 'status': 'installed', 'protected': True, 'reason': 'explicit',
            'depends': [], 'conflicts': [], 'files': [p['path'] for p in data['files']], 'symlinks': [],
            'config_files': [], 'config_hashes': {}, 'installed_at': engine._now(),
            'source': {'url': CHANNEL, 'sha256': manifest_digest}}
        db['updated_at'] = engine._now()
        internal = {
            'var/lib/alp/db.json': json.dumps(db, ensure_ascii=False, indent=2).encode(),
            STATE + '/state.json': json.dumps({'sequence': data['sequence'], 'version': data['version'],
                                             'manifest_sha256': manifest_digest}).encode()}
        writes = {}
        for item in data['files']:
            source = staged / item['path']
            if source.is_file():
                writes[item['path']] = (source, item['mode'])
            elif not installed_matches(root, item):  # skipped as unchanged in unpack(); must still be so
                raise ValueError('Atlanan dosya değişmiş, güncelleme yeniden denenmeli: ' + item['path'])
        for name, content in internal.items():
            source = staged / name
            source.parent.mkdir(parents=True, exist_ok=True)
            source.write_bytes(content)
            writes[name] = (source, 0o644)
        transaction = state_dir / 'transactions' / (str(time.time_ns()))
        transaction.mkdir(parents=True, mode=0o700)
        operations = []
        for number, name in enumerate(sorted(set(writes) | set(data.get('remove', [])))):
            path = target(root, name)
            item = {'path': name, 'existed': path.exists(), 'backup': str(number), 'mode': 0o644}
            if path.exists():
                if not path.is_file():
                    raise ValueError('Dosya olmayan hedef: ' + name)
                item['mode'] = path.stat().st_mode & 0o777
                shutil.copy2(path, transaction / item['backup'])
                with (transaction / item['backup']).open('rb') as saved:
                    os.fsync(saved.fileno())
            operations.append(item)
        atomic(transaction / 'journal.json', json.dumps({'operations': operations}).encode(), 0o600)
        atomic(pending, json.dumps({'transaction': str(transaction.relative_to(state_dir))}).encode(), 0o600)
        try:
            for item in operations:
                path = target(root, item['path'])
                if item['path'] in writes:
                    source, mode = writes[item['path']]
                    atomic(path, source.read_bytes(), mode)
                else:
                    path.unlink(missing_ok=True)
            atomic(transaction / 'committed', b'committed\n', 0o600)
            pending.unlink()
        except BaseException:
            rollback(root, transaction)
            raise
    print('Güncelleme kuruldu:', data['version'])
    print('Değişikliklerin tamamını görmek için oturumu kapatıp açın.')


def main():
    parser = argparse.ArgumentParser(description='alpbahOS imzalı sistem güncellemeleri')
    parser.add_argument('--root', default='/')
    parser.add_argument('--check', action='store_true')
    parser.add_argument('--yes', action='store_true')
    parser.add_argument('--recover', action='store_true')
    parser.add_argument('--manifest', type=Path)
    parser.add_argument('--payload-dir', type=Path)
    args = parser.parse_args()
    root = Path(args.root).resolve()
    if not any(line.strip() in ('ID=alpbahos', 'ID="alpbahos"') for line in (root / 'etc/os-release').read_text().splitlines()):
        raise ValueError('Hedef bir alpbahOS kurulumu değil')
    if args.recover:
        if os.geteuid() != 0:
            raise ValueError('Geri alma için sudo gerekli')
        engine = alp_module(root)
        with engine.DbLock(engine.Paths.resolve(str(root)).lock_file):
            pending = read_json(root / STATE / 'pending.json')
            if not pending:
                print('Yarım kalan sistem güncellemesi yok.'); return
            transaction = root / STATE / pending['transaction']
            if not transaction.resolve().is_relative_to(root / STATE / 'transactions'):
                raise ValueError('Geçersiz işlem günlüğü')
            if (transaction / 'committed').exists():
                (root / STATE / 'pending.json').unlink()
            else:
                rollback(root, transaction)
            print('Güncelleme işlemi kurtarıldı.'); return
    with tempfile.TemporaryDirectory(prefix='alp-system-update-') as temp:
        work = Path(temp)
        manifest = args.manifest
        if manifest:
            signature = Path(str(manifest) + '.sig')
        else:
            manifest, signature = work / 'manifest.json', work / 'manifest.json.sig'
            download(CHANNEL, manifest, 4 * 1024**2)
            download(CHANNEL + '.sig', signature, 65536)
        data = verify_manifest(root, manifest, signature)
        current = read_json(root / STATE / 'state.json', {})
        if data['sequence'] < current.get('sequence', 0):
            raise ValueError('Eski bir güncelleme manifesti reddedildi')
        if data['sequence'] == current.get('sequence', 0):
            print('Sistem güncel:', current.get('version', '')); return
        print('Güncelleme:', data['version'])
        for text in data.get('changes', []):
            print(' -', text)
        if args.check:
            return
        if os.geteuid() != 0:
            raise ValueError('Kurmak için sudo alpbahos-update çalıştırın')
        if not args.yes and input('Güncelleme kurulsun mu? [e/H] ').lower() not in ('e', 'evet', 'y', 'yes'):
            return
        staged = unpack(root, data, work, args.payload_dir)
        apply(root, data, staged, hashlib.sha256(manifest.read_bytes()).hexdigest())


if __name__ == '__main__':
    try:
        main()
    except (OSError, ValueError, subprocess.CalledProcessError, tarfile.TarError) as error:
        print('Güncelleme başarısız:', error, file=sys.stderr)
        raise SystemExit(1)
