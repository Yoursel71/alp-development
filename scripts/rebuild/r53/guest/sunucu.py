#!/usr/bin/env python3
"""Test VM'leri için mini HTTP: GET ile dosya verir, PUT /up/<ad> ile rapor alır (yalnız 127.0.0.1)."""
import http.server, os, sys
ROOT = os.path.dirname(os.path.abspath(__file__))
class H(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *a, **k): super().__init__(*a, directory=ROOT, **k)
    def do_PUT(self):
        name = os.path.basename(self.path)
        if not self.path.startswith('/up/') or not name or name.startswith('.'):
            self.send_error(400); return
        n = int(self.headers.get('Content-Length', 0))
        with open(os.path.join(ROOT, 'up', name), 'wb') as f: f.write(self.rfile.read(n))
        self.send_response(201); self.end_headers()
http.server.ThreadingHTTPServer(('127.0.0.1', int(sys.argv[1]) if len(sys.argv) > 1 else 80), H).serve_forever()
