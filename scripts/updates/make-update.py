#!/usr/bin/env python3
"""Build and sign the next alpbahOS system update (channel: GitHub release `system-updates-v1` in the public
showcase repo Yoursel71/alpbahOS, D194; the dev repo is Yoursel71/alp-development).

Replaces new ISOs for small rounds (owner, 2026-11-26): changes reach installed systems through
`alpbahos-update` / "alpbahOS Güncelleme". Every manifest is cumulative: it keeps the files of the live manifest
and adds/replaces the files from the given stage directories, so a system that skipped an update still gets all.

  make-update.py --stage DIR [--stage DIR ...] --change "Türkçe satır" [...] --name r53 --out OUTDIR \
                 --key ~/.local/share/alpbahos-update-signing/private.pem

Only paths the updater accepts are taken (usr/, etc/xdg/); symlinks and dev files are skipped (the updater refuses
symlinked targets). OUTDIR gets manifest.json, manifest.json.sig, <name>.tar.gz and, when files had to be carried out of a dropped old
archive, <name>-tasinan.tar.gz. Upload the archives first, then manifest + sig (they replace the old ones); delete
from the release only the old archives the new manifest no longer lists.
The private key never goes into the repo.
"""
import argparse
import datetime
import hashlib
import io
import json
import subprocess
import tarfile
import urllib.request
from pathlib import Path

RELEASE = 'https://github.com/Yoursel71/alpbahOS/releases/download/system-updates-v1/'
SKIP = ('usr/include/', 'usr/lib/pkgconfig/', 'usr/share/man/', 'usr/share/doc/', 'usr/share/info/')
NOT_EXEC = ('.ttc', '.ttf', '.otf', '.png', '.jpg', '.webp', '.mp4', '.conf', '.json', '.jsonc', '.txt', '.md',
            '.qml', '.xml', '.desktop', '.svg')


def allowed(rel):
    return (rel.startswith('usr/') or rel.startswith('etc/xdg/')) and not rel.startswith(SKIP) \
        and not rel.endswith('.la')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--stage', action='append', required=True, type=Path)
    ap.add_argument('--change', action='append', required=True)
    ap.add_argument('--name', required=True)
    ap.add_argument('--out', required=True, type=Path)
    ap.add_argument('--key', required=True, type=Path)
    ap.add_argument('--base-manifest', help='file or URL of the current manifest (default: the live one)')
    ap.add_argument('--old-payload', type=Path, help='folder with local copies of the live archives (else downloaded)')
    a = ap.parse_args()

    src = a.base_manifest or RELEASE + 'manifest.json'
    if src.startswith('http'):
        with urllib.request.urlopen(src, timeout=60) as r:
            old = json.load(r)
    else:
        old = json.loads(Path(src).read_text())

    files = {}
    for stage in a.stage:  # later stages win
        for f in sorted(stage.rglob('*')):
            rel = f.relative_to(stage).as_posix()
            if f.is_symlink() or not f.is_file() or not allowed(rel):
                continue
            files[rel] = f
    if not files:
        raise SystemExit('no files to ship')

    a.out.mkdir(parents=True, exist_ok=True)
    tar_path = a.out / f'{a.name}.tar.gz'
    # The updater refuses a path that appears in two archives. An old archive that holds a path we replace is
    # dropped from the manifest, and its other listed files are carried into the new archive.
    wanted_old = {f['path']: f for f in old['files']}
    keep_artifacts, carried = [], {}
    for art in old['artifacts']:
        name = art['url'].rsplit('/', 1)[1]
        if name == tar_path.name:
            continue
        local = (a.old_payload / name) if a.old_payload else a.out / ('old-' + name)
        if not local.exists():
            urllib.request.urlretrieve(art['url'], local)
        if hashlib.sha256(local.read_bytes()).hexdigest() != art['sha256']:
            raise SystemExit(f'old archive checksum mismatch: {name}')
        with tarfile.open(local) as old_tar:
            members = {m.name: m for m in old_tar.getmembers() if m.isfile()}
            if not set(members) & set(files):
                # UPDATE-DELTA-01: the updater skips an archive whose listed paths are all installed already
                keep_artifacts.append({**art, 'paths': sorted(members)})
                continue
            for mname, m in members.items():
                if mname in wanted_old and mname not in files:
                    carried[mname] = (old_tar.extractfile(m).read(), wanted_old[mname]['mode'])
        print(f'{name}: replaced paths inside, dropped; {len(carried)} files carried so far')

    entries = []

    def add(tar, rel, data, mode):
        info = tarfile.TarInfo(rel)
        info.size, info.mode = len(data), mode
        tar.addfile(info, io.BytesIO(data))
        entries.append({'path': rel, 'mode': mode, 'size': len(data), 'sha256': hashlib.sha256(data).hexdigest()})

    with tarfile.open(tar_path, 'w:gz') as tar:
        for rel, f in sorted(files.items()):
            executable = f.stat().st_mode & 0o111 and not rel.endswith(NOT_EXEC)
            add(tar, rel, f.read_bytes(), 0o755 if executable else 0o644)
    # Carried files go into their own archive: the next update that changes one of the new (small, often changing)
    # files then drops only the small archive and does not ship the carried bulk again (2026-11-27: alp.py rode
    # in a 67 MB archive).
    carry_path = a.out / f'{a.name}-tasinan.tar.gz'
    new_artifacts = [tar_path]
    if carried:
        with tarfile.open(carry_path, 'w:gz') as tar:
            for rel, (data, mode) in sorted(carried.items()):
                add(tar, rel, data, mode)
        new_artifacts.insert(0, carry_path)

    new_paths = {e['path'] for e in entries}
    today = datetime.date.today()
    same_day = [v for v in [old['version']] if v.startswith(today.strftime('%Y.%m.%d.'))]
    n = int(same_day[0].rsplit('.', 1)[1]) + 1 if same_day else 1
    manifest = {
        'schema': 1,
        'sequence': old['sequence'] + 1,
        'version': f'{today:%Y.%m.%d}.{n}',
        'valid_until': (today + datetime.timedelta(days=365)).isoformat(),
        'changes': old['changes'] + a.change,
        'files': [f for f in old['files'] if f['path'] not in new_paths] + entries,
        'remove': [p for p in old.get('remove', []) if p not in new_paths],
        'artifacts': keep_artifacts
                     + [{'url': RELEASE + p.name, 'sha256': hashlib.sha256(p.read_bytes()).hexdigest(),
                         'paths': sorted(m.name for m in tarfile.open(p).getmembers() if m.isfile())}
                        for p in new_artifacts],
    }
    mpath = a.out / 'manifest.json'
    mpath.write_text(json.dumps(manifest, ensure_ascii=False, indent=1) + '\n')
    subprocess.run(['openssl', 'pkeyutl', '-sign', '-rawin', '-inkey', str(a.key), '-in', str(mpath),
                    '-out', str(a.out / 'manifest.json.sig')], check=True)
    print(f"{manifest['version']} (sequence {manifest['sequence']}): {len(entries)} new/changed files, "
          f"{len(manifest['files'])} total; " + ", ".join(f"{p.name} {p.stat().st_size / 1048576:.1f} MB"
                                                           for p in new_artifacts))


main()
