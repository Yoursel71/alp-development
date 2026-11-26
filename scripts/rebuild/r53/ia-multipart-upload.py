#!/usr/bin/env python3
# Internet Archive S3 multipart upload (LOW auth), parallel parts. usage: ia_mp.py item file key workers [--abort]
import sys, os, time, threading, configparser, requests, re
from concurrent.futures import ThreadPoolExecutor
c = configparser.ConfigParser(); c.read(os.path.expanduser('~/.config/internetarchive/ia.ini'))
H = {'authorization': f"LOW {c['s3']['access']}:{c['s3']['secret']}"}
item, path, key, workers = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4])
abort = '--abort' in sys.argv
URL = f'https://s3.us.archive.org/{item}/{key}'
PART = 64 * 1048576
size = os.path.getsize(path); n = (size + PART - 1) // PART
r = requests.post(URL + '?uploads', headers=H, timeout=120); r.raise_for_status()
uid = re.search(r'<UploadId>(.*?)</UploadId>', r.text).group(1)
print('uploadId', uid, 'parts', n, flush=True)
etags = {}; sent = [0]; lock = threading.Lock(); t0 = time.time()
def put(i):
    with open(path, 'rb') as f:
        f.seek(i * PART); data = f.read(PART)
    for a in range(30):
        try:
            r = requests.put(f'{URL}?partNumber={i+1}&uploadId={uid}', headers=H, data=data, timeout=900)
            if r.status_code == 200:
                with lock:
                    etags[i+1] = r.headers.get('ETag'); sent[0] += len(data)
                    el = time.time() - t0
                    print(f'part {i+1}/{n} ok  {sent[0]/1048576:.0f}/{size/1048576:.0f} MiB  {sent[0]/1048576/el:.2f} MiB/s', flush=True)
                return
            print(f'part {i+1} HTTP {r.status_code} {r.text[:120]}', flush=True)
        except Exception as e:
            print(f'part {i+1} hata {e}', flush=True)
        time.sleep(min(60, 5 * (a + 1)))
    raise RuntimeError(f'part {i+1} failed')
with ThreadPoolExecutor(workers) as ex:
    list(ex.map(put, range(n)))
if abort:
    requests.delete(f'{URL}?uploadId={uid}', headers=H, timeout=120); print('ABORTED (test)'); sys.exit(0)
body = '<CompleteMultipartUpload>' + ''.join(f'<Part><PartNumber>{p}</PartNumber><ETag>{etags[p]}</ETag></Part>' for p in sorted(etags)) + '</CompleteMultipartUpload>'
for a in range(10):
    r = requests.post(f'{URL}?uploadId={uid}', headers=H, data=body, timeout=3600)
    print('complete', r.status_code, r.text[:300], flush=True)
    if r.status_code == 200: break
    time.sleep(30)
print(f'BITTI {size/1048576:.0f} MiB {time.time()-t0:.0f}s', flush=True)
