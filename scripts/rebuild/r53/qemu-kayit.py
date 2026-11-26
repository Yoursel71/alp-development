#!/usr/bin/env python3
"""QEMU ekran kaydı: QMP screendump ile saniyede N kare PNG alır, durunca ffmpeg ile H.264 MP4 yapar.

Kullanım:
  qemu-kayit.py <qmp-soketi> <çıktı.mp4> [--fps 12] [--sure SANİYE]
Kaydı erken bitirmek için: touch <çıktı.mp4>.dur
QEMU'yu şununla başlat:  -qmp unix:/tmp/.../qmp.sock,server=on,wait=off
"""
import argparse, json, os, shutil, socket, subprocess, sys, tempfile, time

FFMPEG = os.path.expanduser('~/araclar/ffmpeg/bin/ffmpeg')


class QMP:
    def __init__(self, path):
        self.s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        self.s.connect(path)
        self.f = self.s.makefile('rwb')
        self._read()                       # greeting
        self.cmd('qmp_capabilities')

    def _read(self):
        while True:
            line = self.f.readline()
            if not line:
                raise ConnectionError('QMP bağlantısı kapandı')
            msg = json.loads(line)
            if 'event' not in msg:
                return msg

    def cmd(self, name, **args):
        self.f.write(json.dumps({'execute': name, 'arguments': args}).encode() + b'\n')
        self.f.flush()
        reply = self._read()
        if 'error' in reply:
            raise RuntimeError(reply['error'])
        return reply.get('return')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('sock')
    ap.add_argument('out')
    ap.add_argument('--fps', type=float, default=12)
    ap.add_argument('--sure', type=float, default=600)
    a = ap.parse_args()
    q = QMP(a.sock)
    frames = tempfile.mkdtemp(prefix='kayit-', dir=os.path.dirname(os.path.abspath(a.out)))
    stop = a.out + '.dur'
    start = time.monotonic()
    n = 0
    period = 1.0 / a.fps
    try:
        while time.monotonic() - start < a.sure and not os.path.exists(stop):
            t = time.monotonic()
            path = os.path.join(frames, f'{n:06d}.png')
            q.cmd('screendump', filename=path, format='png')
            n += 1
            time.sleep(max(0.0, period - (time.monotonic() - t)))
    except (ConnectionError, KeyboardInterrupt) as e:
        print('kayıt durdu:', e, file=sys.stderr)
    real_fps = n / max(0.001, time.monotonic() - start)
    print(f'{n} kare, gerçek hız {real_fps:.1f} fps')
    if n:
        subprocess.run([FFMPEG, '-v', 'error', '-y', '-framerate', f'{real_fps:.3f}', '-i', os.path.join(frames, '%06d.png'),
                        '-vf', 'scale=trunc(iw/2)*2:trunc(ih/2)*2,format=yuv420p', '-c:v', 'libx264', '-preset', 'slow',
                        '-crf', '18', '-movflags', '+faststart', a.out], check=True)
        print('yazıldı:', a.out)
    shutil.rmtree(frames, ignore_errors=True)
    if os.path.exists(stop):
        os.remove(stop)


if __name__ == '__main__':
    main()
